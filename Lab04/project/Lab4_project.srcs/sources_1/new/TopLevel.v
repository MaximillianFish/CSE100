`timescale 1ns / 1ps

module top (
    input clkin,
    input [15:0] sw,
    input btnU,
    input btnC,
    input btnR,
    output [3:0] an,
    output [6:0] seg,
    output [15:0] led,
    output dp
);


//Clocks
    wire clk;
    wire qsec;
    wire digsel;
// qsec useage as detailed by manual
    qsec_clks slowit ( //slowit is high 4 times a second
        .clkin(clkin),
        .greset(btnR),
        .clk(clk),
        .digsel(digsel),
        .qsec(qsec));

//Edge detecting the button inputs
    wire go_pressed;
    wire select_pressed;
    
    edgeDetector go_button(
        .clk(clk),
        .button(btnC),
        .edge_o(go_pressed));
    
    edgeDetector select_button(
        .clk(clk),
        .button(btnU),
        .edge_o(select_pressed));


//Time counter for T and R
    wire [5:0] count;
    wire reset_timers;
    wire two_secs;
    wire four_secs;

    time_counter TC(
       .clk(clk),
       .dec(qsec),
       .Din(6'b010000),
       .ld(reset_timers),
       .reset(1'b0),
       .Count(count)
    );
    
    // 2sec and 4sec
    //These work by setting the initial countdown value for time_counter to either 8 or 16. Then it counts down from there at 4Hz
    assign two_secs = (count == 6'd8); ################################# HERE ####################
    assign four_secs = (count == 6'd0); ############################# HERE #################

//LSFR for the T and (maybe) R values
    wire [7:0] RNG_out;

    lfsr RNG(
        .clk(clk),
        .reset(1'b0),
        .Lfsr(RNG_out));  

//FF register for the T value to be loaded when load_t is higih
    wire load_t;
    wire [5:0] T_val;
    
    FDRE #(.INIT(1'b0)) T_0 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[0]), .Q(T_val[0]));
    FDRE #(.INIT(1'b0)) T_1 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[1]), .Q(T_val[1]));
    FDRE #(.INIT(1'b0)) T_2 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[2]), .Q(T_val[2]));
    FDRE #(.INIT(1'b0)) T_3 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[3]), .Q(T_val[3]));
    FDRE #(.INIT(1'b0)) T_4 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[4]), .Q(T_val[4]));
    FDRE #(.INIT(1'b0)) T_5 (.C(clk), .CE(load_t), .R(1'b0), .D(RNG_out[5]), .Q(T_val[5]));

//FF register for the value of R, plus the cheats
    wire load_r;
    wire [5:0] R_val;
    wire [5:0] T_plusOne;
    wire [5:0] T_minOne;
    wire [5:0] R_nextUp;
    
    //add and sub 1 for when sw[8] or sw[7] is high, respecivly
    adder6 add_one (.A(T_val), .B(6'b000000),  .cin(1'b1), .s(T_plusOne));
    adder6 sub_one (.A(T_val), .B(6'b111111), .cin(1'b0), .s(T_minOne));
    
    //checks for switch activation (does not do switch piority since an Ed post said to not worry abotu that.)
    // cascading ternery operators. I remember these from my highschool CS class, its like nested FOR loops
    assign R_nextUp = sw[8] ? T_plusOne :
                       sw[7] ? T_minOne :
                       sw[6] ? T_val :
                       RNG_out[5:0];
    //FF's to store value, wheather it be natural or cheat value
    FDRE #(.INIT(1'b0)) R0 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[0]), .Q(R_val[0]));
    FDRE #(.INIT(1'b0)) R1 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[1]), .Q(R_val[1]));
    FDRE #(.INIT(1'b0)) R2 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[2]), .Q(R_val[2]));
    FDRE #(.INIT(1'b0)) R3 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[3]), .Q(R_val[3]));
    FDRE #(.INIT(1'b0)) R4 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[4]), .Q(R_val[4]));
    FDRE #(.INIT(1'b0)) R5 (.C(clk), .CE(load_r), .R(1'b0), .D(R_nextUp[5]), .Q(R_val[5]));


//Win condition, comparing A and B, and setting correct
    wire A_greaterThan_R;
    wire A_lessThan_R;
    wire player_correct;
    
    //just comparing the values for the sake of the game knowing which is which.
    compare cmp (
        .A(T_val),
        .B(R_val),
        .A_gt_B(A_greaterThan_R),
        .A_lt_B(A_lessThan_R));
    
    //player based action judged against the games knowlage of what is true
        //    assign player_correct = (sw[0] & A_greaterThan_R) | (~sw[0] & A_lessThan_R); Initial one where i was checking backwards to rules
    assign player_correct = (sw[0] & A_lessThan_R) | (~sw[0] & A_greaterThan_R);
    



// FSM
    //if i had some of these above the LED's Scoring section it would error and just say they were "implicitly defined" here, becuase of the FSM using them
    wire show_t;
    wire show_r;
    wire shl;
    wire shr;
    wire flash_both;
    wire flash_alternating;
    
    //actual FSM handling triggering and timing, no data though
    fsm FSM(
        .clk(clk),
        .go(go_pressed),
        .select(select_pressed),
        .four_secs(four_secs), // Four second counter
        .two_secs(two_secs), // Two second counter
        .correct(player_correct), // Player set Higher correctly
        .load_t(load_t), // Load a random T value to FFs
        .load_r(load_r), // Load a random R value to FFs
        .show_t(show_t), // Display T on an[3:2]
        .show_r(show_r), // Display R on an[1:0]
        .reset_timer(reset_timers), // Reset the time counter (for four_secs and two_secs)
        .shr(shr), // Shift right
        .shl(shl), // Shift left
        .flash_both(flash_both), // Flash an[3:2] and an[1:0] in unison
        .flash_alt(flash_alternating) // Flash an[3:2] and an[1:0] alternatingly
    );
    

//LED's scoring
    wire [15:0] LED_score;
    
    led_shifter LED_shifter(
    .clk(clk),
    .inp(shl), //if shl is acitve then the input but is 1 since its a win, otherwise its a 0, which shl will be when the lose case occurs
    .shl(shl), // Shift left, one bit per clock cycle
    .shr(shr), // Shift right, one bit per clock cycle.
    .reset(1'b0),
    .Leds(LED_score));    
    
    assign led = LED_score; //actually tie the led light chain to the led bar on the board
    

//Display
    //nearly identical to what I had in lab3, but now the segmnets also need to flash and need to be blank, so it needs more logic
    
  //new display stuff for lab4
    
    //blinking all the digits, this is the flashing of the screen when lose or noAction happens
    wire blink;
    FDRE #(.INIT(1'b0)) blink_ff (.C(clk), .CE(qsec), .R(1'b0), .D(~blink), .Q(blink)); //D is ~blink since the screen is low acitivated, not high
    
    //what each digit should show, T on the left pair and R on the right pair
    wire [15:0] dispValue;
    //zero padding out to 8 bits since T and R are 6 bits, but display works in 4 bit sizes. 
    //And breaking the extended values into the 4 displays to be shown
    assign dispValue = { {2'b00, T_val[5:4]}, T_val[3:0],
                         {2'b00, R_val[5:4]}, R_val[3:0] };
    
  //old display stuff i reused from lab3
    wire [3:0] selectorSel;
    wire [3:0] hexValue;
    ringCounter RC (.clk(clk), .reset(1'b0), .advance(digsel), .Ring(selectorSel));
    selector SEL (.Sel(selectorSel), .N(dispValue), .H(hexValue));
    hex7seg DISP (.N(hexValue), .Seg(seg));
    assign dp = 1'b1;
    
    //annodes also changed, need to gate them to show allowed segments durring the number display and the flashing alternativly part
    // NEW: which digits are allowed to be visible right now
    wire t_vis, r_vis;
    assign t_vis = show_t | (flash_alternating &  blink) | (flash_both & blink);
    assign r_vis = show_r | (flash_alternating & ~blink) | (flash_both & blink);
    
    assign an[3] = ~(selectorSel[3] & t_vis);
    assign an[2] = ~(selectorSel[2] & t_vis);
    assign an[1] = ~(selectorSel[1] & r_vis);
    assign an[0] = ~(selectorSel[0] & r_vis);
    
    
    
   
endmodule