`timescale 1ns / 1ps


module fsm(
    input clk,
    input go,
    input select,
    input four_secs, // Four second counter
    input two_secs, // Two second counter
    input correct, // Player set Higher correctly
    output load_t, // Load a random T value to FFs
    output load_r, // Load a random R value to FFs
    output show_t, // Display T on an[3:2]
    output show_r, // Display R on an[1:0]
    output reset_timer, // Reset the time counter (for four_secs and two_secs)
    output shr, // Shift right
    output shl, // Shift left
    output flash_both, // Flash an[3:2] and an[1:0] in unison
    output flash_alt // Flash an[3:2] and an[1:0] alternatingly
);

// ######################################## internal wires ###########################3########
    wire q_idle, q_show_t, q_blank, q_show_r, q_win, q_lose, q_noact;
    wire d_idle, d_show_t, d_blank, d_show_r, d_win, d_lose, d_noact;
    wire [6:0] state; //gives current state of the machine. Helpful for debugging in waveform, should see 1-hot wave form
    //wire error; // if state is not one hot, throws error to be seen in waveform

// ############################################# state logic #########################################################
    //state is the 1-hot state, q_idle is MSB and q_noact is LSB
    //             {6       5         4        3         2      1       0       }
    assign state = {q_idle, q_show_t, q_blank, q_show_r, q_win, q_lose, q_noact};
    
    //error is a 1 on the waveform when state is not 1-hot
        //assign error = CHECKING FOR ONLY 1 VALUE HIGH, LOTS OF ORS?

    
    // idle state is active when: recieves (4_sec from win or lose or noAct) OR (~go from idle)
    assign d_idle = (four_secs & state[2]) | (four_secs & state[1]) | (four_secs & state[0]) | (~go & state[6]);
    
    // show_t state is active when: recieves (go from idle) OR (~2sec from showT)
    assign d_show_t = (go & state[6]) | (~two_secs & state[5]);
    
    // blank state is active when: recieves (2sec from show_t) OR (~2sec from blank)
    assign d_blank = (two_secs & state[5]) | (~two_secs & state[4]);
    
    // show_R state is active when: recieves (2sec from blank) OR (~select and ~2sec from show_R)
    assign d_show_r = (two_secs & state[4]) | (~select & ~two_secs & state[3]);
    
    // win state is active when: recieves (select & correct from show_r) OR (~4sec from win)
    assign d_win = (select & correct & state[3]) | (~four_secs & state[2]);
    
    // lose state is active when: recieves (select & ~correct from show_r) OR (~4sec from lose)
    assign d_lose = (select & ~correct & state[3]) | (~four_secs & state[1]);
    
    // noAct state is active when: recieves (~select & 2sec from show_r) OR (~4sec from noAct)
    assign d_noact = (~select & state[3] & two_secs) | (~four_secs & state[0]);
    
    
// ################################################ action logic ################################################
    //check state and entry condition OR state and exit condition to trigger actions such as 2sec or dispaly_t
    
    //load_t is active right when ENTERING showT, needs idle state and go signal
    assign load_t = state[6] & go;
    
    //load_r is active right when ENTERING showR, needs blank and 2sec
    assign load_r = state[4] & two_secs;
    
    //show_t is active right when ENTERING show_t and STAYS for all of show_t
    assign show_t = q_show_t;
    
    //show_r is active right when ENTERING show_r and STAYS for all of show_r
    assign show_r = q_show_r;
    
    //reset_timer is active every time a timer is started; timer used for every state, so its called at the transition of each state
    assign reset_timer = (state[6] & go) | (state[5] & two_secs) | (state[4] & two_secs) | (state[3] & (select | two_secs)) | (state[2] & four_secs) | (state[1] & four_secs) | (state[0] & four_secs);
    
    //shr is active when lose is exited; from lose AND 4secs
    assign shr = (state[1] & four_secs);
    
    //shl is active when win is exited; from win AND 4secs
    assign shl = (state[2] & four_secs);
    
    //flash_both is active when in lose or noact state
    assign flash_both = (state[1]) | (state[0]);
    
    //flash_alt is active when in win state
    assign flash_alt = (state[2]);

    
// ############################################### FF's for 1 hot states ##############################################

    // Reset makes idle FF high since its the default state. 
    // reset is tied to 0 since there is no reset input to this state, it just keep looping. Reset handled hardware level, btnR is tied to reset of board in master file
    // CE is tied to 1 since it should always be checking for state changes
    FDRE #(.INIT(1'b1)) idle   (.C(clk), .CE(1'b1), .R(1'b0), .D(d_idle), .Q(q_idle));    
    FDRE #(.INIT(1'b0)) show_T (.C(clk), .CE(1'b1), .R(1'b0), .D(d_show_t), .Q(q_show_t));
    FDRE #(.INIT(1'b0)) blank  (.C(clk), .CE(1'b1), .R(1'b0), .D(d_blank), .Q(q_blank));
    FDRE #(.INIT(1'b0)) show_R (.C(clk), .CE(1'b1), .R(1'b0), .D(d_show_r), .Q(q_show_r));
    FDRE #(.INIT(1'b0)) win    (.C(clk), .CE(1'b1), .R(1'b0), .D(d_win), .Q(q_win));
    FDRE #(.INIT(1'b0)) lose   (.C(clk), .CE(1'b1), .R(1'b0), .D(d_lose), .Q(q_lose));
    FDRE #(.INIT(1'b0)) no_Act (.C(clk), .CE(1'b1), .R(1'b0), .D(d_noact), .Q(q_noact));
    


endmodule