`timescale 1ns / 1ps

module FSM_Test_Bench();

    reg  clk, go, select, four_secs, two_secs, correct; // fsm inputs
    wire load_t, load_r, show_t, show_r, reset_timer, shl, shr, flash_both, flash_alt; // fsm outputs

// actual FSM from the fsm file
    fsm fsm_test (
        .clk(clk), .go(go), .select(select),
        .four_secs(four_secs), .two_secs(two_secs), .correct(correct),
        .load_t(load_t), .load_r(load_r),
        .show_t(show_t), .show_r(show_r),
        .reset_timer(reset_timer),
        .shr(shr), .shl(shl),
        .flash_both(flash_both), .flash_alt(flash_alt)
    );

// 1-hot bus to look at in the wave form to confirm its actually 1-hot
    wire [6:0] state = fsm_test.state;

// basically same clock as pre lab
    initial begin
        clk = 1'b0; //clock starts at 0
        forever #20 clk = ~clk;
    end



// actual FSM testing
    initial begin
        // setting values to 0 to start. Will mess with their values durring testing.
        go = 1'b0; select = 1'b0; correct = 1'b0; two_secs = 1'b0; four_secs = 1'b0;

        // let FSM idle for 200ns, so can confirm it stays in idle with no GO inputs. And that it defaults into Idle from the state FF's
        #200;

// ###################### WIN ###############################################
        go = 1'b1;
        #40; //220 ns: IDLE transitions to SHOW_T 
        go = 1'b0;
        #40;
        #40;
        #40;
        #40; // sit in SHOW_T

        two_secs = 1'b1;
        #40; //420 ns: SHOW_T transitions to BLANK 
        two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; // sit in BLANK

        two_secs = 1'b1;
        #40; //620 ns: BLANK transitions to SHOW_R 
        two_secs = 1'b0;
        #40;
        #40; // sit in SHOW_R

        correct = 1'b1;
        #40; // 740 ns: switch put in the right position. But select isnt pressed yet
        select = 1'b1;
        #40; // 780 ns: SHOW_R transitions to WIN since select was pressed
        select = 1'b0; //depress select
        #40;
        #40;
        #40;
        #40;
        #40;
        #40; // sit in WIN, flash_alt should be high now

        four_secs = 1'b1;
        #40; // 1060 ns: WIN transitions to IDLE 
        four_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; // padding until next test

// ##################################### LOSE ################################
        go = 1'b1;
        #40; //1260 ns: IDLE transitions to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //1460 ns: SHOW_T transitions to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; // 1660 ns: BLANK transitions to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        correct = 1'b0;
        #40; //1780 ns: switch in the wrong position
        select = 1'b1;
        #40; // 1820 ns: SHOW_R transitions to LOSE since correct was 0
        select = 1'b0; //depress select
        #40;
        #40;
        #40;
        #40;
        #40;
        #40; //sit in LOSE, flashing together is high now instead of flashing_alt, since this is lose

        four_secs = 1'b1;
        #40; //2100 ns: LOSE transitions to IDLE 
        four_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; //padding time

// ########################## NO ACTION #######################
        go = 1'b1;
        #40; //2300 ns: IDLE transitions to SHOW_T 
        go = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //2500 ns: SHOW_T transitions to BLANK 
        two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; // sit in BLANK

        two_secs = 1'b1;
        #40; //2700 ns: BLANK transitions to SHOW_R 
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R. Select is never pressed

        two_secs = 1'b1;
        #40; //2820 ns: SHOW_R transitions to NO_ACT 
        two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40;
        #40;
        #40; //sit in NO_ACT, screen is flashing together, just like lose

        four_secs = 1'b1;
        #40; //3100 ns: NO_ACT transitions to IDLE 
        four_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; //padding time again

// ############# SELECT and 2SEC happen at the same time ########################################
        go = 1'b1;
        #40; //3300 ns: IDLE transitions to SHOW_T 
        go = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //3500 ns: SHOW_T transitions to BLANK 
        two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //3700 ns: BLANK transitions to SHOW_R 
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        correct = 1'b1;
        #40; //3820 ns: switch in the right position
        select = 1'b1;
        two_secs = 1'b1; // select and 2sec arrive on the same rising edge (no #40 between them)
        #40; //3860 ns: SHOW_R transitions to WIN, NO_ACT should never appear
        select = 1'b0; two_secs = 1'b0;
        #40;
        #40;
        #40;
        #40;
        #40;
        #40; //sit in WIN, flashing alternately

        four_secs = 1'b1;
        #40; //4140 ns: WIN transitions to IDLE 
        four_secs = 1'b0;
        #40;
        #40;
        #40;
        #40; //final time pad.

        $finish; //Every delay added together is 4320 ns (Took way to long to add everything up)
    end
endmodule