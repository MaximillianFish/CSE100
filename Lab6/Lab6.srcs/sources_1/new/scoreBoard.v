`timescale 1ns / 1ps


module scoreBoard(
    input clk, appleHitGround, appleCaught, frameStart,
    output [2:0] lives,
    output [7:0] score // [7:4] is tens place in 7seg, [3:0] is ones
//    output dead
    );
    
    
// timing since caught and hitGround are levels, not transitions
    wire caughtTick, hitTick;
    assign caughtTick = appleCaught & frameStart;
    assign hitTick = appleHitGround & frameStart;
    
// lives starts at 4 (init value of FF's) and goes down for each hitGround instance, and for future goldenApple they go back up
    wire [2:0] livesD;
    assign livesD = (hitTick & (lives != 3'd0)) ? (lives - 3'd1) : //checks for the hit tick and that lives is not already 0, then decrements
                    lives; // else, keeps lives the same
                        
    FDRE #(.INIT(1'b0)) livesFF_0 (.C(clk), .CE(1'b1), .R(1'b0), .D(livesD[0]), .Q(lives[0]));
    FDRE #(.INIT(1'b0)) livesFF_1 (.C(clk), .CE(1'b1), .R(1'b0), .D(livesD[1]), .Q(lives[1]));
    FDRE #(.INIT(1'b1)) livesFF_2 (.C(clk), .CE(1'b1), .R(1'b0), .D(livesD[2]), .Q(lives[2]));

    
//score starts at 0 and goes up by 1 for each appleCaught. Its 1 hot to just say which apple has been caught
    //score decodes into 10's and 1's place for the screen since its displaying in decimal, not hex. So limit is 99
    wire [3:0] ones, tens, onesD, tensD;
    wire onesMax, maxed;
    assign onesMax = (ones == 4'd9); //display is 0-9 
    assign maxed = (tens == 4'd9) & onesMax; //checks for fully maxed score (congrats if you can get it!!)

    assign onesD = (caughtTick & ~maxed) ? //caught and not maxed
                   (onesMax ? 4'd0 : //checks for already maxed ones, and resets to 0
                   ones + 4'd1) : //else increment ones
                   ones; // stay the same
    assign tensD = (caughtTick & ~maxed) ? //checks if caught and not maxed
                   (onesMax ? tens + 4'd1 : // if ones are at limit then increment tens
                   tens) : //else stay same
                   tens; //if maxed stay same
                

    //FF's for ones
    FDRE #(.INIT(1'b0)) onesFF0 (.C(clk), .CE(1'b1), .R(1'b0), .D(onesD[0]), .Q(ones[0]));
    FDRE #(.INIT(1'b0)) onesFF1 (.C(clk), .CE(1'b1), .R(1'b0), .D(onesD[1]), .Q(ones[1]));
    FDRE #(.INIT(1'b0)) onesFF2 (.C(clk), .CE(1'b1), .R(1'b0), .D(onesD[2]), .Q(ones[2]));
    FDRE #(.INIT(1'b0)) onesFF3 (.C(clk), .CE(1'b1), .R(1'b0), .D(onesD[3]), .Q(ones[3]));
    //FF's for tens
    FDRE #(.INIT(1'b0)) tensFF0 (.C(clk), .CE(1'b1), .R(1'b0), .D(tensD[0]), .Q(tens[0]));
    FDRE #(.INIT(1'b0)) tensFF1 (.C(clk), .CE(1'b1), .R(1'b0), .D(tensD[1]), .Q(tens[1]));
    FDRE #(.INIT(1'b0)) tensFF2 (.C(clk), .CE(1'b1), .R(1'b0), .D(tensD[2]), .Q(tens[2]));
    FDRE #(.INIT(1'b0)) tensFF3 (.C(clk), .CE(1'b1), .R(1'b0), .D(tensD[3]), .Q(tens[3]));
    
    //bring tens and ones together for the final output to the display
    assign score = {tens, ones};
    
endmodule
