`timescale 1ns / 1ps

module FSM( //Mealy FSM since its output is on the transition when button pressed
    input clk, btnC, frameStart,
    input [1:0] lives, // player starts with 4, but do golden apples in the extra credit go above this value? should I add another bit?
    input [7:0] picked, //need to finish picker file
    output [1:0] gameStatus, 
    output [7:0] startFall // takes picker file input and times it for the apples themselves
    );
    
// setting the game status
    //00 is paused, 01 is playing, 10 is dead
    //conditonal value for gameStatus
    wire [1:0] gameStatusD;
    assign gameStatusD = ((gameStatus[0] == gameStatus[1]) &  (gameStatus[1] == 1)) ? 2'b00 ://checking for 11 value, which is invalid and resets the game to paused
                         (btnC & (gameStatus == 2'b00)) ? 2'b01 : //checking for paused state and button press, then goes into playing state
                         ((gameStatus == 2'b01) & (lives == 2'b00)) ? 2'b10 ://checking for game and no lives, goes into dead if both are true
                         {gameStatus[1],gameStatus[0]}; //stays at whatever gameStatus currently is if nothing is happening
    
    //FF to make it syncronous
    FDRE #(.INIT(1'b0)) gameStatus0 (.C(clk), .R(1'b0), .CE(1'b1), .D(gameStatusD[0]), .Q(gameStatus[0]));
    FDRE #(.INIT(1'b0)) gameStatus1 (.C(clk), .R(1'b0), .CE(1'b1), .D(gameStatusD[1]), .Q(gameStatus[1]));


// sending signal to drop the apples

    //4second timer to say drop apple now
    //every 4 seconds an apple is chosen to fall, if its not ripe it doenst fall. move onto the next 4 second count
    // its a one frame high signal. Taking the vibe from my apple.v file where it counts down the amount of frames to act as the 4 second timer
    wire [8:0] topOf4Sec, fourSecCountdownD, fourSecCountdown;
    wire fourSecs;
    assign topOf4Sec = 8'd240; //240 frames takes 4 seconds to run through at 60fps
    assign fourSecCountdownD = (fourSecs) ? topOf4Sec : //if its been 4 seconds, reset back to top value to count down from
                               (frameStart & (gameStatus==2'b01)) ? fourSecCountdown-1 : //checks for new frame then counts down one time. Dont need to worry about overflow bit since it should reset before its limits
                               fourSecCountdownD; //if its not a new frame, do nothing 
    assign fourSecs = (fourSecCountdown <= 0) ? 1'b1 : 1'b0; //shoot high for the time where the countdown reached 4 seconds. Checking < as well for saftey
                //tehcnically fourSecs is conditional here, but the fourSecCountdown is "sudo-syncronous" with framestart, so fourSecs acts sudo-syncronus here too.
        
        
    //using the 4second timer to send the drop signal
    // startFall's FF's. One hot for simplicity. Checking its a new frame and its been four seconds
    FDRE #(.INIT(1'b0)) startFallFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[0]), .Q(startFall[0]));
    FDRE #(.INIT(1'b0)) startFallFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[1]), .Q(startFall[1]));
    FDRE #(.INIT(1'b0)) startFallFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[2]), .Q(startFall[2]));
    FDRE #(.INIT(1'b0)) startFallFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[3]), .Q(startFall[3]));
    FDRE #(.INIT(1'b0)) startFallFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[4]), .Q(startFall[4]));
    FDRE #(.INIT(1'b0)) startFallFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[5]), .Q(startFall[5]));
    FDRE #(.INIT(1'b0)) startFallFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(fourSecs & frameStart & picked[6]), .Q(startFall[6]));

    
    
    
endmodule
