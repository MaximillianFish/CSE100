`timescale 1ns / 1ps

//State maching driving all the timings for the game

module fsm(
    input  clk,
    input  go, //btnC pressed pulse
    input  pressedL, // Input_Latch: left answered
    input  pressedR, // Input_Latch: right answered
    input  two_secs, // time counter = 8 (not using == this time!)
    input  four_secs, // time counter = 0 (not using == this time!)
    input  game_over, // combination from the score registers
    output load_t, // Load a random T value to FFs
    output load_r, // Load a random R value to FFs
    output reset_timer, // time counter ld
    output update, // 1 clock wide. apply score changes
    output flash_start, // 1 clock wide. reset the LED pattern registers
    output [6:0] state // one hot states. for the waveform/debug. making it an output instead of just an internal wire like i did for lab4
);


// ######################################## internal wires ###########################3########
    wire q_idle, q_show_t, q_blank, q_show_r, q_flash, q_update, q_over;
    wire d_idle, d_show_t, d_blank, d_show_r, d_flash, d_update, d_over;
    

    wire both_pressed;
    wire any_pressed;
    wire exit_window;

    assign both_pressed = pressedL & pressedR;
    assign any_pressed  = pressedL | pressedR;
    // 2 second window for answering ends when both players answer or time is up
    assign exit_window  = both_pressed | two_secs;



// ############################################# state logic #########################################################
    //state is the 1-hot states
    //             {6       5         4        3         2        1           0       }
    assign state = {q_idle, q_show_t, q_blank, q_show_r, q_flash, q_update, q_over};

    
    // idle state is active when: the guess window just closed with nobody pressing (round over, no flash, no score change) 
    // OR the score just updated and the game is not over 
    // OR we are still waiting in idle (no Go yet)
    assign d_idle = (exit_window & ~any_pressed & state[3]) | (~game_over & state[1]) | (~go & state[6]);
    
    // show_t state is active when: Go is pressed in idle (T loads on this edge) OR we are still inside the 2secs that T is displayed in
    assign d_show_t = (go & state[6]) | (~two_secs & state[5]);
    
    // blank state is active when: the 2secs of showing T just ended OR we are still inside the 2secs the display stays empty for
    assign d_blank = (two_secs & state[5]) | (~two_secs & state[4]);
    
    // show_r state is active when: the blank 2secs just ended (R loads on this edge. Includes the cheat switches) OR the guess window is still open (not both pressed and not 2secs yet)
    assign d_show_r = (two_secs & state[4]) | (~exit_window & state[3]);
    
    // flash state is active when: the window closed and at least one player pressed (there is SOME outcome to show) OR the 4secs of LED flashing is not over yet
    assign d_flash = (exit_window & any_pressed & state[3]) | (~four_secs & state[2]);
    
    // update state is active when: the 4secs of flashing just ended. this is just one clock, 
    // this is the one cycle that shifts the score
    assign d_update = (four_secs & state[2]);
    
    // over state is active when: the score was just updated and the game ended (someone hit 6, or ONLY one player hit 0) OR it is already over, game over is forever (unlike lab 4 which was infinite looping)
    assign d_over = (game_over & state[1]) | (state[0]);
    
    
// ################################################ action logic ################################################
    //check state and entry condition OR state and exit condition to trigger actions such as 2sec or dispaly_t
    
    //load_t is active right when ENTERING showT, needs idle state and go signal
    assign load_t = state[6] & go;
    
    //load_r is active right when ENTERING showR, needs blank and 2sec
    assign load_r = state[4] & two_secs;
    
    // flash_start is active right when ENTERING flash, resets the LED pattern registers
    assign flash_start = (exit_window & any_pressed & state[3]);
    
    // update is active right when LEAVING flash, this is the clock that shifts the score
    assign update = (four_secs & state[2]);
    
    // reset_timer is active on every transition into a timed phase, it reloads the time counter
    assign reset_timer = (go & state[6]) | (two_secs & state[5]) | (two_secs & state[4]) | (exit_window & state[3]) | (four_secs & state[2]);    

    
// ############################################### FF's for 1 hot states ##############################################

    // Reset makes idle FF high since its the default state. 
    // reset is tied to 0 since there is no reset input to this state, it just keep looping. Reset handled hardware level, btnR is tied to reset of board in master file
    // CE is tied to 1 since it should always be checking for state changes
    FDRE #(.INIT(1'b1)) idle   (.C(clk), .CE(1'b1), .R(1'b0), .D(d_idle), .Q(q_idle));    
    FDRE #(.INIT(1'b0)) show_T (.C(clk), .CE(1'b1), .R(1'b0), .D(d_show_t), .Q(q_show_t));
    FDRE #(.INIT(1'b0)) blank  (.C(clk), .CE(1'b1), .R(1'b0), .D(d_blank), .Q(q_blank));
    FDRE #(.INIT(1'b0)) show_R (.C(clk), .CE(1'b1), .R(1'b0), .D(d_show_r), .Q(q_show_r));
    FDRE #(.INIT(1'b0)) flash  (.C(clk), .CE(1'b1), .R(1'b0), .D(d_flash),  .Q(q_flash));
    FDRE #(.INIT(1'b0)) upd    (.C(clk), .CE(1'b1), .R(1'b0), .D(d_update), .Q(q_update));
    FDRE #(.INIT(1'b0)) over   (.C(clk), .CE(1'b1), .R(1'b0), .D(d_over),   .Q(q_over));
    


endmodule