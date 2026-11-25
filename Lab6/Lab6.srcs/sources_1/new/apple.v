`timescale 1ns / 1ps


module apple(
    input clk, frameStart, startFall,
    input [1:0] gameStatus,
    input [9:0] playerXPos, appleXPos, appleStartYPos,
    output [9:0] appleYPos,
    output [7:0] ripeness,
    output visible, caught, hitGround
    );
    
// constants
    wire [9:0] playerY, groundY;
    wire [7:0] ripeMax, flashMax;
    wire [3:0] appleSize;
    assign appleSize = 4'd10; 
    assign playerY = 10'd450; //top of player
    assign groundY = 10'd460; //top of ground
    assign ripeMax = 8'd240; //240 frames to become ripe, 4 seconds
    assign flashMax = 8'd120; // 120 frame for flashing, this is 2 seconds
    
    

// phase of the apple. rippening, falling, or flashing 
    wire [1:0] ripePhase, fallPhase, flashPhase;
    assign ripePhase = 2'b00;
    assign fallPhase = 2'b01;
    assign flashPhase = 2'b10;
    
// state of apple
    wire [1:0] phase, phaseNext;
    wire [9:0] appleYNext;
    wire [7:0] ripenessCount, ripenessNext;
    wire [6:0] flashCount, flashNext;
    
    
// events
    wire playing, tick, ripe, overlap, resetApple;
    assign playing = (gameStatus == 2'b01); //gamestatus 01 is playing, anythingelse is paused or dead
    assign tick = frameStart & playing;
    assign ripe = (ripenessCount == ripeMax);

    // checking for position matching with player
    assign overlap = (playerXPos + appleSize > appleXPos) &
                     (playerXPos < appleXPos + appleSize) &
                     (playerY + appleSize > appleYPos) &
                     (playerY < appleYPos + appleSize);

    assign caught = (phase == fallPhase) & overlap;
    assign hitGround = (phase == fallPhase) & ~overlap & (appleYPos + appleSize >= groundY);
    assign resetApple = caught | hitGround;
    
    
        
    
// next state with the priority order baked in
    //basically an FSM chaning apple phases on certain inputs. Mealy state machine becuase phaseNext (the output) changes on transitions
    assign phaseNext = ((phase == ripePhase) & startFall & ripe) ? fallPhase : //fully ripe and startfall is called, go to fall phase
                       ((phase == fallPhase) & tick & resetApple) ? flashPhase : //falling and resetApple is called, go to flash phase
                       ((phase == flashPhase) & tick & (flashCount == 0)) ? ripePhase : //flashing phase and done flashing, start ripening
                       phase; //no phase transition
    //incrementing YPos with each frame as its falling
    assign appleYNext = (resetApple & tick) ? appleStartYPos : //if reset bring apple back to initial Y pos
                        (~playing) ? appleStartYPos : //if not playing, like in paused, it loads the apple starting position. Was having issues with it spawing in FF init location instead of value declared for the particular apple
                        ((phase == fallPhase) & tick) ? appleYPos + 10'd1 : //if falling and theres a tick, increment position down by 1
                         appleYPos; //otherwise stay in same place
    //incrementing ripeness with each frame
    assign ripenessNext = (resetApple & tick) ? 8'd0 : //if apple is reset the ripeness goes back to 0
                          ((phase == ripePhase) & tick & ~ripe) ? ripenessCount + 8'd1 : //if ripening but not fully ripe, increment ripeness
                          ripenessCount; //otherwise stay the same ripeness
    //incrementing flashing
    assign flashNext = ((phase == fallPhase) & tick & resetApple) ? flashMax : //if falling and reset then flash gets reset
                       ((phase == flashPhase) & tick & (flashCount != 0)) ? flashCount - 7'd1 : //if flashing and flash is not done yet, decrement down
                       flashCount; //wait if nothing special is happening
                       
                   
// FFs: phase is 2 wide, appleY is 10 wide, ripeness is 8 wide, flash is 7 wide
// INIT: phase=00, appleY=d160, ripeness=0, flash=0
    //phase
    FDRE #(.INIT(1'b0)) phaseFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(phaseNext[0]), .Q(phase[0]));
    FDRE #(.INIT(1'b0)) phaseFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(phaseNext[1]), .Q(phase[1]));
    //appleY
    FDRE #(.INIT(1'b0)) appleYFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[0]), .Q(appleYPos[0]));
    FDRE #(.INIT(1'b0)) appleYFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[1]), .Q(appleYPos[1]));
    FDRE #(.INIT(1'b0)) appleYFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[2]), .Q(appleYPos[2]));
    FDRE #(.INIT(1'b0)) appleYFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[3]), .Q(appleYPos[3]));
    FDRE #(.INIT(1'b0)) appleYFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[4]), .Q(appleYPos[4]));
    FDRE #(.INIT(1'b0)) appleYFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[5]), .Q(appleYPos[5]));
    FDRE #(.INIT(1'b0)) appleYFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[6]), .Q(appleYPos[6]));
    FDRE #(.INIT(1'b0)) appleYFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[7]), .Q(appleYPos[7]));
    FDRE #(.INIT(1'b0)) appleYFF8 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[8]), .Q(appleYPos[8]));
    FDRE #(.INIT(1'b0)) appleYFF9 (.C(clk), .R(1'b0), .CE(1'b1), .D(appleYNext[9]), .Q(appleYPos[9]));
    //ripenessCounter
    FDRE #(.INIT(1'b0)) ripenessFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[0]), .Q(ripenessCount[0]));
    FDRE #(.INIT(1'b0)) ripenessFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[1]), .Q(ripenessCount[1]));
    FDRE #(.INIT(1'b0)) ripenessFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[2]), .Q(ripenessCount[2]));
    FDRE #(.INIT(1'b0)) ripenessFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[3]), .Q(ripenessCount[3]));
    FDRE #(.INIT(1'b0)) ripenessFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[4]), .Q(ripenessCount[4]));
    FDRE #(.INIT(1'b0)) ripenessFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[5]), .Q(ripenessCount[5]));
    FDRE #(.INIT(1'b0)) ripenessFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[6]), .Q(ripenessCount[6]));
    FDRE #(.INIT(1'b0)) ripenessFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(ripenessNext[7]), .Q(ripenessCount[7]));
    //flashCounter
    FDRE #(.INIT(1'b0)) flashFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[0]), .Q(flashCount[0]));
    FDRE #(.INIT(1'b0)) flashFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[1]), .Q(flashCount[1]));
    FDRE #(.INIT(1'b0)) flashFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[2]), .Q(flashCount[2]));
    FDRE #(.INIT(1'b0)) flashFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[3]), .Q(flashCount[3]));
    FDRE #(.INIT(1'b0)) flashFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[4]), .Q(flashCount[4]));
    FDRE #(.INIT(1'b0)) flashFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[5]), .Q(flashCount[5]));
    FDRE #(.INIT(1'b0)) flashFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(flashNext[6]), .Q(flashCount[6]));

// outputs
    assign ripeness = ripenessCount;
    assign visible = (phase != flashPhase) ? 1'b1 : flashCount[3]; //if not flashing then it is visible, if it is flashing check flashCount status        
    
endmodule
