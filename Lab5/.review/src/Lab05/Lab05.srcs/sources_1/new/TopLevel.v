`timescale 1ns / 1ps

module top (
    input clkin,
    input [15:0] sw,
    input btnU,
    input btnC,
    input btnL,
    input btnR,
    input btnD,
    output [3:0] an,
    output [6:0] seg,
    output [15:0] led,
    output dp
);

// ######################## internal wires ########################
    wire clk, qsec, digsel;

    wire go_p, btnL_p, btnR_p; // button pulses

    wire [5:0] count;
    wire two_secs, four_secs, reset_timer;

    wire [7:0] rng;
    wire [5:0] T_val, R_val;
    wire [5:0] T_plus1, T_minus1, R_next;
    wire load_t, load_r;

    wire [6:0] state;
    wire update, flash_start;

    wire pressedL, higherL, pressedR, higherR;
    wire winL, loseL, winR, loseR;
    wire correctL, correctR;

    wire [5:0] scoreL, scoreR, ledsL, ledsR;
    wire game_over;

    wire [3:0] sel, hexval;
    wire [6:0] seg_raw;
    wire [15:0] disp;
    wire t_vis, r_vis, over;

// ###################### clocks ###############
    qsec_clks slowit (
        .clkin(clkin),
        .greset(btnD),
        .clk(clk),
        .digsel(digsel),
        .qsec(qsec));

// ########### buttons #############################
    edgeDetector go_edge    (.clk(clk), .reset(1'b0), .button(btnC), .edge_o(go_p));
    edgeDetector left_edge  (.clk(clk), .reset(1'b0), .button(btnL), .edge_o(btnL_p));
    edgeDetector right_edge (.clk(clk), .reset(1'b0), .button(btnR), .edge_o(btnR_p));

// ############################# timer #######
    time_counter TC (
        .clk(clk),
        .dec(qsec),
        .Din(6'd16),
        .ld(reset_timer),
        .reset(1'b0),
        .Count(count));

    // 16 counts at 4Hz is 4 seconds, so 8 is the 2 second mark
    // This got me flagged for using ==, an illegal operator in lab 4. Fixed with proper checking with gates
    assign two_secs  = ~(count[5] | count[4] | ~count[3] | count[2] | count[1] | count[0]);
    assign four_secs = ~(count[5] | count[4] | count[3] | count[2] | count[1] | count[0]);

// ############## random T and R ###########################
    lfsr RNG (.clk(clk), .reset(1'b0), .Lfsr(rng));

    FDRE #(.INIT(1'b0)) T0 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[0]), .Q(T_val[0]));
    FDRE #(.INIT(1'b0)) T1 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[1]), .Q(T_val[1]));
    FDRE #(.INIT(1'b0)) T2 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[2]), .Q(T_val[2]));
    FDRE #(.INIT(1'b0)) T3 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[3]), .Q(T_val[3]));
    FDRE #(.INIT(1'b0)) T4 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[4]), .Q(T_val[4]));
    FDRE #(.INIT(1'b0)) T5 (.C(clk), .CE(load_t), .R(1'b0), .D(rng[5]), .Q(T_val[5]));

    // +1 and -1 of T for the cheat switches. same as lab4
    adder6 add_one (.A(T_val), .B(6'b000000), .cin(1'b1), .s(T_plus1));
    adder6 sub_one (.A(T_val), .B(6'b111111), .cin(1'b0), .s(T_minus1));

    // sw8 beats sw7 beats sw6, otherwise take the random value. same as last lab
    assign R_next = sw[8] ? T_plus1 :
                    sw[7] ? T_minus1 :
                    sw[6] ? T_val :
                    rng[5:0];

    FDRE #(.INIT(1'b0)) R0 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[0]), .Q(R_val[0]));
    FDRE #(.INIT(1'b0)) R1 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[1]), .Q(R_val[1]));
    FDRE #(.INIT(1'b0)) R2 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[2]), .Q(R_val[2]));
    FDRE #(.INIT(1'b0)) R3 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[3]), .Q(R_val[3]));
    FDRE #(.INIT(1'b0)) R4 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[4]), .Q(R_val[4]));
    FDRE #(.INIT(1'b0)) R5 (.C(clk), .CE(load_r), .R(1'b0), .D(R_next[5]), .Q(R_val[5]));

// ########################### fsm #######################
    fsm FSM (
        .clk(clk),
        .go(go_p),
        .pressedL(pressedL),
        .pressedR(pressedR),
        .two_secs(two_secs),
        .four_secs(four_secs),
        .game_over(game_over),
        .load_t(load_t),
        .load_r(load_r),
        .reset_timer(reset_timer),
        .update(update),
        .flash_start(flash_start),
        .state(state));

// #################### player answers ###########################
// clear = idle, in_guess = show_r
    Input_Latch latchL (.clk(clk), .clear(state[6]), .in_guess(state[3]), .press(btnL_p), .sw(sw[15]), .pressed(pressedL), .higher(higherL));
    Input_Latch latchR (.clk(clk), .clear(state[6]), .in_guess(state[3]), .press(btnR_p), .sw(sw[0]), .pressed(pressedR), .higher(higherR));

// ############################# referee #############################
    referee ref0 (
        .T(T_val),
        .R(R_val),
        .pressedL(pressedL),
        .higherL(higherL),
        .pressedR(pressedR),
        .higherR(higherR),
        .winL(winL),
        .loseL(loseL),
        .winR(winR),
        .loseR(loseR),
        .correctL(correctL),
        .correctR(correctR)); 

// ########################## score ######################
// the score only moves on the one update clock, so at the end of the flash
    score_display sdL (.clk(clk), .qsec(qsec), .add(update & winL), .sub(update & loseL), .flash_start(flash_start), .flash_en(state[2]), .mode({correctL, loseL}), .leds(ledsL), .points(scoreL));

    score_display sdR (.clk(clk), .qsec(qsec), .add(update & winR), .sub(update & loseR), .flash_start(flash_start), .flash_en(state[2]), .mode({correctR, loseR}), .leds(ledsR), .points(scoreR));

    // 6 points is all LEDs, 0 points is none, and ONLY one player at 0 ends it
    // 6 points is all six LEDs lit, 0 points is none of them
    wire all_L, all_R, none_L, none_R;
    assign all_L  = scoreL[0] & scoreL[1] & scoreL[2] & scoreL[3] & scoreL[4] & scoreL[5];
    assign all_R  = scoreR[0] & scoreR[1] & scoreR[2] & scoreR[3] & scoreR[4] & scoreR[5];
    assign none_L = ~(scoreL[0] | scoreL[1] | scoreL[2] | scoreL[3] | scoreL[4] | scoreL[5]);
    assign none_R = ~(scoreR[0] | scoreR[1] | scoreR[2] | scoreR[3] | scoreR[4] | scoreR[5]);

    // only ONE player at 0 ends it, both at 0 keeps playing
    assign game_over = all_L | all_R | (none_L ^ none_R);

// ########################## leds ###########################
// the left player's bar is mirrored, so led[15] is their first point and the
// unlit LED in the win pattern walks the other way
    assign led = { ledsL[0], ledsL[1], ledsL[2], ledsL[3], ledsL[4], ledsL[5], 4'b0000, ledsR[5:0] };

// ######################## 7 segment #######################
    ringCounter RC (.clk(clk), .reset(1'b0), .advance(digsel), .Ring(sel));
    selector SEL (.Sel(sel), .N(disp), .H(hexval));
    hex7seg DISP (.N(hexval), .Seg(seg_raw));

    // T on the left pair, R on the right pair
    assign disp = { {2'b00, T_val[5:4]}, T_val[3:0],
                    {2'b00, R_val[5:4]}, R_val[3:0] };

    // which digits are allowed on screen right now
    assign t_vis = state[5] | state[2]; // show_t or flash
    assign r_vis = state[3] | state[2]; // show_r or flash
    assign over  = state[0];

    assign an[3] = over ? 1'b0 : ~(sel[3] & t_vis);
    assign an[2] = over ? 1'b0 : ~(sel[2] & t_vis);
    assign an[1] = over ? 1'b0 : ~(sel[1] & r_vis);
    assign an[0] = over ? 1'b0 : ~(sel[0] & r_vis);

    // game over shows only the decimal points
    assign seg = over ? 7'b1111111 : seg_raw;
    assign dp  = over ? 1'b0 : 1'b1;

endmodule