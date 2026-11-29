`timescale 1ns / 1ps

module FSM( //Mealy FSM since its output is on the transition when button pressed
    input clk, btnC, frameStart,
    input [2:0] lives, // player starts with 4, but do golden apples in the extra credit go above this value? should I add another bit?
    input [7:0] picked,
    output [1:0] gameStatus, 
    output [7:0] startFall
    );
    
// setting the game status
    //00 is paused, 01 is playing, 10 is dead
    //conditonal value for gameStatus
    wire [1:0] gameStatusD;
    assign gameStatusD = ((gameStatus[0] == gameStatus[1]) &  (gameStatus[1] == 1)) ? 2'b00 ://checking for 11 value, which is invalid and resets the game to paused
                         (btnC & (gameStatus == 2'b00)) ? 2'b01 : //checking for paused state and button press, then goes into playing state
                         ((gameStatus == 2'b01) & (lives == 3'b000)) ? 2'b10 ://checking for game and no lives, goes into dead if both are true
                         {gameStatus[1], gameStatus[0]}; //stays at whatever gameStatus currently is if nothing is happening
    
    //FF to make it syncronous
    FDRE #(.INIT(1'b0)) gameStatus0 (.C(clk), .R(1'b0), .CE(1'b1), .D(gameStatusD[0]), .Q(gameStatus[0]));
    FDRE #(.INIT(1'b0)) gameStatus1 (.C(clk), .R(1'b0), .CE(1'b1), .D(gameStatusD[1]), .Q(gameStatus[1]));


// sending signal to drop the apples

    //4second timer to say drop apple now
    //every 4 seconds an apple is chosen to fall, if its not ripe it doenst fall. move onto the next 4 second count
    // its a one frame high signal. Taking the vibe from my apple.v file where it counts down the amount of frames to act as the 4 second timer
    wire [8:0] topOf4Sec, fourSecCountdownD, fourSecCountdown;
    wire fourSecs;
    assign topOf4Sec = 9'd240; //240 frames takes 4 seconds to run through at 60fps 
    assign fourSecCountdownD = (fourSecCountdown == 9'd0) ? topOf4Sec : //if its been 4 seconds, reset back to top value to count down from
                               (frameStart & (gameStatus==2'b01)) ? fourSecCountdown-1 : //checks for new frame then counts down one time
                               fourSecCountdown; //if its not a new frame, do nothing 
    assign fourSecs = (fourSecCountdown == 9'd1); //high on the frameStart that decrements 1 to 0
    //4sec FF's for actual syncronus countdown. Somehow missed this before so the counter was useless
    FDRE #(.INIT(1'b0)) fourSecFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[0]), .Q(fourSecCountdown[0]));
    FDRE #(.INIT(1'b0)) fourSecFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[1]), .Q(fourSecCountdown[1]));
    FDRE #(.INIT(1'b0)) fourSecFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[2]), .Q(fourSecCountdown[2]));
    FDRE #(.INIT(1'b0)) fourSecFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[3]), .Q(fourSecCountdown[3]));
    FDRE #(.INIT(1'b1)) fourSecFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[4]), .Q(fourSecCountdown[4]));
    FDRE #(.INIT(1'b1)) fourSecFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[5]), .Q(fourSecCountdown[5]));
    FDRE #(.INIT(1'b1)) fourSecFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[6]), .Q(fourSecCountdown[6]));
    FDRE #(.INIT(1'b1)) fourSecFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[7]), .Q(fourSecCountdown[7]));
    FDRE #(.INIT(1'b0)) fourSecFF8 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecCountdownD[8]), .Q(fourSecCountdown[8]));
        
        
    //using the 4second timer to send the drop signal
// startFall's FF's. One hot for simplicity. Checking its a new frame and its been four seconds
    FDRE #(.INIT(1'b0)) startFallFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd0)), .Q(startFall[0]));
    FDRE #(.INIT(1'b0)) startFallFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd1)), .Q(startFall[1]));
    FDRE #(.INIT(1'b0)) startFallFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd2)), .Q(startFall[2]));
    FDRE #(.INIT(1'b0)) startFallFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd3)), .Q(startFall[3]));
    FDRE #(.INIT(1'b0)) startFallFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd4)), .Q(startFall[4]));
    FDRE #(.INIT(1'b0)) startFallFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd5)), .Q(startFall[5]));
    FDRE #(.INIT(1'b0)) startFallFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd6)), .Q(startFall[6]));
    FDRE #(.INIT(1'b0)) startFallFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & (picked[2:0] == 3'd7)), .Q(startFall[7])); 

    
    
    
endmodule
