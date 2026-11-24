`timescale 1ns / 1ps


module scoreBoard(
    input clk, appleHitGround, appleCaught,
    output [2:0] lives,
    output [7:0] score 
//    output dead
    );
    
// lives starts at 4 (init value of FF's) and goes down for each hitGround instance, and for future goldenApple they go back up
    wire [3:0] livesD;
    assign livesD = (lives==3'd0) ? 1'b0 : // if there are no lives left, keep it at 0
                    (appleHitGround != 1'b0) ? (lives - 3'd1) : //checks for appele hit ground and takes a life away
                    lives; //if there are still lives, and there is no hit ground signal then just leave it as is
                        
    FDRE #(.INIT(1'b0)) livesFF_0 (.C(clk), .CE(1'b1), .R(reset), .D(livesD[0]), .Q(lives[0]));
    FDRE #(.INIT(1'b0)) livesFF_1 (.C(clk), .CE(1'b1), .R(reset), .D(livesD[1]), .Q(lives[1]));
    FDRE #(.INIT(1'b1)) livesFF_2 (.C(clk), .CE(1'b1), .R(reset), .D(livesD[2]), .Q(lives[2]));

    
//score starts at 0 and goes up by 1 for each appleCaught. Its 1 hot to just say which apple has been caught
    wire [7:0] scoreD;
    assign scoreD = (score == 8'b11111111) ? 8'd99 ://if score is maxed out then keep displaying max score, 99 (not using hex for this)
                    (appleCaught) ? (score+1'd1) : //if the apple is caught then increment the score by 1
                    score; //if not caught then just keep the same value
    
    FDRE #(.INIT(1'b0)) scoreFF_0 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[0]), .Q(score[0]));
    FDRE #(.INIT(1'b0)) scoreFF_1 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[1]), .Q(score[1]));
    FDRE #(.INIT(1'b0)) scoreFF_2 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[2]), .Q(score[2]));
    FDRE #(.INIT(1'b1)) scoreFF_3 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[3]), .Q(score[3]));
    FDRE #(.INIT(1'b0)) scoreFF_4 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[4]), .Q(score[4]));
    FDRE #(.INIT(1'b0)) scoreFF_5 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[5]), .Q(score[5]));
    FDRE #(.INIT(1'b0)) scoreFF_6 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[6]), .Q(score[6]));
    FDRE #(.INIT(1'b1)) scoreFF_7 (.C(clk), .CE(1'b1), .R(reset), .D(scoreD[7]), .Q(score[7]));
    
    
endmodule
