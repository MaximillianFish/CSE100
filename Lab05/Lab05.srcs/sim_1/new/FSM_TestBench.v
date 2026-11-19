`timescale 1ns / 1ps

module FSM_Test_Bench();

    reg clk, go, two_secs, four_secs;
    reg [5:0] T, R; // frozen values the ref compares
    reg btnL, btnR; // 1 clock press pulses
    reg sw15, sw0; // higher switches
    reg qsec; // 1 clock out of 16, like the real qsec clks

    wire load_t, load_r, reset_timer, update, flash_start;
    wire [6:0] state;

    wire pressedL, higherL, pressedR, higherR;
    wire winL, loseL, winR, loseR;
    wire correctL, correctR;

    wire [5:0] scoreL;
    wire [5:0] scoreR;
    wire [5:0] ledL;
    wire [5:0] ledR;
    wire game_over;

// state is {idle, show_t, blank, show_r, flash, update, over}
    fsm fsm_test (
        .clk(clk),
        .go(go),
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

// the two answer latches
    Input_Latch latchL (.clk(clk), .clear(state[6]), .in_guess(state[3]), .press(btnL), .sw(sw15), .pressed(pressedL), .higher(higherL));
    Input_Latch latchR (.clk(clk), .clear(state[6]), .in_guess(state[3]), .press(btnR), .sw(sw0), .pressed(pressedR), .higher(higherR));

// the ref
    referee ref0 (.T(T), .R(R), .pressedL(pressedL), .higherL(higherL), .pressedR(pressedR), .higherR(higherR), .winL(winL), .loseL(loseL), .winR(winR), .loseR(loseR), .correctL(correctL), .correctR(correctR));

// the score blocks, they start at 3 points on their own
    score_display sdL (.clk(clk), .qsec(qsec), .add(update & winL), .sub(update & loseL), .flash_start(flash_start), .flash_en(state[2]), .mode({correctL, loseL}), .leds(ledL), .points(scoreL));
    score_display sdR (.clk(clk), .qsec(qsec), .add(update & winR), .sub(update & loseR), .flash_start(flash_start), .flash_en(state[2]), .mode({correctR, loseR}), .leds(ledR), .points(scoreR));

// 6 points is all LEDs, 0 points is none, and only ONE player at 0 ends it
    assign game_over = (scoreL == 6'b111111) | (scoreR == 6'b111111) | ((scoreL == 6'b000000) ^ (scoreR == 6'b000000));

// basically same clock as pre lab
    initial begin
        clk = 1'b0; //clock starts at 0
        forever #20 clk = ~clk;
    end

// qsec only for the flashing patterns
    reg [3:0] qcount;
    initial qcount = 4'd0;

    always @(posedge clk) begin
        qcount <= qcount + 1'b1;
        qsec <= (qcount == 4'd15);
    end


// actual FSM testing
    initial begin
        // setting values to 0 to start. Will mess with their values durring testing.
        go = 1'b0; two_secs = 1'b0; four_secs = 1'b0;
        btnL = 1'b0; btnR = 1'b0; sw15 = 1'b0; sw0 = 1'b0; qsec = 1'b0;

        // T and R never move, T=10 and R=15 so higher high is the right answer
        T = 6'd10;
        R = 6'd15;

        // let FSM idle for 200ns, so can confirm it stays in idle with no GO inputs
        #200;

// ######## (a) BOTH CORRECT #########################
        go = 1'b1; sw15 = 1'b1; sw0 = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1; btnR = 1'b1;
        #40; //both presses latched
        btnL = 1'b0; btnR = 1'b0;
        #40; //both answered, SHOW_R goes to FLASH
        #40;
        #40;
        #40; //sit in FLASH, win pattern on both sides

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE, score moves here
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

// ########### (b) BOTH WRONG ##########################
        #40; //padding
        go = 1'b1; sw15 = 1'b0; sw0 = 1'b0;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40; //sit in SHOW_R

        btnL = 1'b1; btnR = 1'b1;
        #40; //presses latched, higher low for both so both wrong
        btnL = 1'b0; btnR = 1'b0;
        #40; //window closed, SHOW_R goes to FLASH
        #40;
        #40; //sit in FLASH, lose pattern on both sides

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

// ######################## (c) L RIGHT R WRONG ##########
        #40; //padding
        go = 1'b1; sw15 = 1'b1; sw0 = 1'b0;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1; btnR = 1'b1;
        #40; //presses latched, L right and R wrong
        btnL = 1'b0; btnR = 1'b0;
        #40; //window closed, SHOW_R goes to FLASH
        #40;
        #40; //L flashes win, R flashes lose

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

// ###################### (d) ONLY L PRESSES, RIGHT ##########
        #40; //padding
        go = 1'b1; sw15 = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1; //only L answers
        #40; //L press latched, R still has not answered
        btnL = 1'b0;
        #40;
        #40; //still in SHOW_R, one answer so the window stays open

        two_secs = 1'b1;
        #40; //window times out, SHOW_R goes to FLASH
        two_secs = 1'b0;
        #40;
        #40; //L flashes win, R just shows its score

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

// ######################## (e) ONLY L PRESSES, WRONG ########################
        #40; //padding
        go = 1'b1; sw15 = 1'b0;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1;
        #40; //L press latched, higher low so its wrong
        btnL = 1'b0;
        #40;
        #40; //still in SHOW_R

        two_secs = 1'b1;
        #40; //window times out, SHOW_R goes to FLASH
        two_secs = 1'b0;
        #40;
        #40; //L flashes lose, R just shows its score

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

// ################### (f) NO ACTION ##########################
// nobody presses, round is over right away, no flashing and no score change
        #40; //padding
        go = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_R, select is never pressed

        two_secs = 1'b1;
        #40; //window closed with no answer, SHOW_R goes to IDLE, no flash
        two_secs = 1'b0;
        #40;
        #40; //sit in IDLE

// ############### (g) GAME OVER #################################
// L goes 3 goes to 4 goes to 5 goes to 6, the third round ends the game
        #40; //padding
        go = 1'b1; sw15 = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1;
        #40; //L press latched and its right
        btnL = 1'b0;
        #40;
        #40; //still in SHOW_R

        two_secs = 1'b1;
        #40; //window closed, SHOW_R goes to FLASH
        two_secs = 1'b0;
        #40;
        #40; //L flashes win

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE, L goes 3 goes to 4
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE, 4 points is not game over

        #40; //padding
        go = 1'b1; sw15 = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1;
        #40; //L press latched
        btnL = 1'b0;
        #40;
        #40; //still in SHOW_R

        two_secs = 1'b1;
        #40; //window closed, SHOW_R goes to FLASH
        two_secs = 1'b0;
        #40;
        #40; //L flashes win

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE, L goes 4 goes to 5
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to IDLE

        #40; //padding
        go = 1'b1; sw15 = 1'b1;
        #40; //go pressed, IDLE goes to SHOW_T
        go = 1'b0;
        #40;
        #40; //sit in SHOW_T

        two_secs = 1'b1;
        #40; //SHOW_T goes to BLANK
        two_secs = 1'b0;
        #40;
        #40;
        #40; //sit in BLANK

        two_secs = 1'b1;
        #40; //BLANK goes to SHOW_R
        two_secs = 1'b0;
        #40;
        #40; //sit in SHOW_R

        btnL = 1'b1;
        #40; //L press latched
        btnL = 1'b0;
        #40;
        #40; //still in SHOW_R

        two_secs = 1'b1;
        #40; //window closed, SHOW_R goes to FLASH
        two_secs = 1'b0;
        #40;
        #40; //L flashes win

        four_secs = 1'b1;
        #40; //FLASH goes to UPDATE, L goes 5 goes to 6
        four_secs = 1'b0;
        #40;
        #40; //UPDATE goes to OVER, 6 points ends the game

// game over is forever, go should do nothing now
        #40;
        go = 1'b1;
        #40; //still OVER
        go = 1'b0;
        #40;
        go = 1'b1;
        #40; //still OVER after a second go
        go = 1'b0;
        #40; //final time pad

        $finish;
    end
endmodule