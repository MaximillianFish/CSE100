`timescale 1ns / 1ps


module player(
    input clk, btnL, btnR, frameStart,
    input [1:0] gameStatus,
    output [9:0] playerXPos, //This is the upper left corner of the player
    
    input [9:0] visibleScreenWidth, //start at 1, not 0
    input [3:0] borderWidth,
    input [3:0] playerSize
    );
    
//players conditional location
    wire [9:0] playerXPosConditional;
    wire [9:0] incrementingPos;
    wire [9:0] decrementingPos;
    wire canMoveRight, canMoveLeft;
    
    //checks for game still playable (gameStatus 10 is dead)
    assign canMoveRight = (gameStatus != 2'b10) & (playerXPos < (visibleScreenWidth - borderWidth - playerSize)); 
    assign canMoveLeft  = (gameStatus != 2'b10) & (playerXPos > borderWidth);
    assign incrementingPos = canMoveRight ? (playerXPos + 1) : playerXPos; //becuase of the border check, the + never exceeds bus width
    assign decrementingPos = canMoveLeft ? (playerXPos - 1) : playerXPos; //becuase of the border check, the - never exceeds bus width

    
    assign playerXPosConditional = (gameStatus == 0) ? 10'd300 : //defaulting to x=300 if in paused state (this happens after 1 clock cycle)
                                   (btnR & btnL) ? playerXPos : //checks for both buttons, then does nothing if both pressed
                                   btnR ? incrementingPos : //checks if btnL is pressed
                                   btnL ? decrementingPos : //checks if btnR is pressed
                                   playerXPos; //stays put if nothing was pressed
    
    
//syncronus player position FF
    //only move on new frame, CE tied to frameStart
    // and init the FF's to start outside of the border instead of at 0. Wouldnt let me use borderWidth[i] so im just defaulting to middle of screen with constants
//    wire [9:0] startingPosition;
//    assign startingposition = 10'd300; oh well, it starts at 300, not dynamic for this situation but its a static dimension screen anyway
    
    FDRE #(.INIT(1'b0)) playerXposFF0 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[0]), .Q(playerXPos[0]));
    FDRE #(.INIT(1'b0)) playerXposFF1 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[1]), .Q(playerXPos[1]));
    FDRE #(.INIT(1'b1)) playerXposFF2 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[2]), .Q(playerXPos[2]));
    FDRE #(.INIT(1'b1)) playerXposFF3 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[3]), .Q(playerXPos[3]));
    FDRE #(.INIT(1'b0)) playerXposFF4 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[4]), .Q(playerXPos[4]));
    FDRE #(.INIT(1'b1)) playerXposFF5 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[5]), .Q(playerXPos[5]));
    FDRE #(.INIT(1'b0)) playerXposFF6 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[6]), .Q(playerXPos[6]));
    FDRE #(.INIT(1'b0)) playerXposFF7 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[7]), .Q(playerXPos[7]));
    FDRE #(.INIT(1'b1)) playerXposFF8 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[8]), .Q(playerXPos[8]));
    FDRE #(.INIT(1'b0)) playerXposFF9 (.C(clk), .R(1'b0), .CE(frameStart), .D(playerXPosConditional[9]), .Q(playerXPos[9]));
    
    
    
    
    
    
    
    
endmodule
