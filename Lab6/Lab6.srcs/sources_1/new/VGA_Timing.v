`timescale 1ns / 1ps

module VGA_Timing(
    input clk,
    input [11:0] colorIn, //R,G, and B are all 4 wide, in total full color is 12 bits wide
    output [9:0] currentV, currentH, VNext, HNext, //10 bits wide to accomodate full screen width and height
    output HSync, VSync, inActive, frameStart,
    output [11:0] colorOut
    );
    
// current X and Y position. These are the current locations for the current pixel
    wire [9:0] currentHD, currentVD; //place holders for what gets passed into the current FF's
    
    //these are 0 indexed, so 799 is the end of the screen
    //increments H position until it hits the end of the screen
    assign currentHD = (currentH == 799) ? 10'b0 : currentH + 10'b1; // adding truncates MSB which is fine since screen is only 800 wide, not 1024 which is limit of 10 bits
    assign currentVD = (currentH == 799) ? // checking if its at end of H
                      ((currentV == 524) ? // checking if its at end of V
                      10'b0 : currentV+10'b1) // if end of V go back to 0, else increment
                      : currentV; // no change if its not the end of H
                      
    //FF's for storing this info and waiting until the next clock
    FDRE #(.INIT(1'b0)) currentHFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[0]), .Q(currentH[0]));
    FDRE #(.INIT(1'b0)) currentHFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[1]), .Q(currentH[1]));
    FDRE #(.INIT(1'b0)) currentHFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[2]), .Q(currentH[2]));
    FDRE #(.INIT(1'b0)) currentHFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[3]), .Q(currentH[3]));
    FDRE #(.INIT(1'b0)) currentHFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[4]), .Q(currentH[4]));
    FDRE #(.INIT(1'b0)) currentHFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[5]), .Q(currentH[5]));
    FDRE #(.INIT(1'b0)) currentHFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[6]), .Q(currentH[6]));
    FDRE #(.INIT(1'b0)) currentHFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[7]), .Q(currentH[7]));
    FDRE #(.INIT(1'b0)) currentHFF8 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[8]), .Q(currentH[8]));
    FDRE #(.INIT(1'b0)) currentHFF9 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentHD[9]), .Q(currentH[9]));
    
    FDRE #(.INIT(1'b0)) currentVFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[0]), .Q(currentV[0]));
    FDRE #(.INIT(1'b0)) currentVFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[1]), .Q(currentV[1]));
    FDRE #(.INIT(1'b0)) currentVFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[2]), .Q(currentV[2]));
    FDRE #(.INIT(1'b0)) currentVFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[3]), .Q(currentV[3]));
    FDRE #(.INIT(1'b0)) currentVFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[4]), .Q(currentV[4]));
    FDRE #(.INIT(1'b0)) currentVFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[5]), .Q(currentV[5]));
    FDRE #(.INIT(1'b0)) currentVFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[6]), .Q(currentV[6]));
    FDRE #(.INIT(1'b0)) currentVFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[7]), .Q(currentV[7]));
    FDRE #(.INIT(1'b0)) currentVFF8 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[8]), .Q(currentV[8]));
    FDRE #(.INIT(1'b0)) currentVFF9 (.C(clk), .R(1'b0), .CE(1'b1), .D(currentVD[9]), .Q(currentV[9]));

// next X and Y position. This is combinational, not sequencial
    assign HNext = currentHD; //using currentHD since its updated to be the next H position right after the FF assigns currentH. Not tied to a clock, just always one ahead
    assign VNext = currentVD;
    
// HSync and VSync
    // Vsync be low only from 490 to 491 vertical (starting at 1, not 0)
    // Hsync be low only from 656 to 725 horozntal (starting at 1, not 0)
    wire [9:0] VsyncTop, VsyncBottom, HsyncLeft, HsyncRight; 
    wire VSyncD, HSyncD;
    assign VsyncTop = 489;
    assign VsyncBottom = 490;
    assign HsyncLeft = 655;
    assign HsyncRight = 750;
    assign VSyncD = ~( (currentV>=VsyncTop) & (currentV<=VsyncBottom) );
    assign HSyncD = ~( (currentH>=HsyncLeft) & (currentH<=HsyncRight) );
    //FF's to make syncronous
    FDRE #(.INIT(1'b1)) VSyncFF (.C(clk), .R(1'b0), .CE(1'b1), .D(VSyncD), .Q(VSync));
    FDRE #(.INIT(1'b1)) HSyncFF (.C(clk), .R(1'b0), .CE(1'b1), .D(HSyncD), .Q(HSync));

// inActive
    //640x480 active area
    assign inActive = (currentH <= 639) & (currentV<=479);
    
    wire nextInActive; // for use with the color out so it checks the pixel ahead, which is what color in is looking at anyway
    assign nextInActive = (HNext <= 640) & (HNext >= 1) & (VNext<=479);
    
// frameStart
    //frame starts at very last pixel, which is off screen, could also check if nextH and nextV are 0,0
    assign frameStart = (currentH == 799) & (currentV == 524);
    
// colorOut
    //takes in the color in from the VGA drawing file (which determines color for next pixel) and pushes it for the current pixel
    // gates the color so its only drawing in the visible region
    FDRE #(.INIT(1'b0)) colorOutFF0 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[0] : 1'b0), .Q(colorOut[0]));
    FDRE #(.INIT(1'b0)) colorOutFF1 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[1] : 1'b0), .Q(colorOut[1]));
    FDRE #(.INIT(1'b0)) colorOutFF2 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[2] : 1'b0), .Q(colorOut[2]));
    FDRE #(.INIT(1'b0)) colorOutFF3 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[3] : 1'b0), .Q(colorOut[3]));
    FDRE #(.INIT(1'b0)) colorOutFF4 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[4] : 1'b0), .Q(colorOut[4]));
    FDRE #(.INIT(1'b0)) colorOutFF5 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[5] : 1'b0), .Q(colorOut[5]));
    FDRE #(.INIT(1'b0)) colorOutFF6 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[6] : 1'b0), .Q(colorOut[6]));
    FDRE #(.INIT(1'b0)) colorOutFF7 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[7] : 1'b0), .Q(colorOut[7]));
    FDRE #(.INIT(1'b0)) colorOutFF8 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[8] : 1'b0), .Q(colorOut[8]));
    FDRE #(.INIT(1'b0)) colorOutFF9 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[9] : 1'b0), .Q(colorOut[9]));
    FDRE #(.INIT(1'b0)) colorOutFF10 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[10] : 1'b0), .Q(colorOut[10]));
    FDRE #(.INIT(1'b0)) colorOutFF11 (.C(clk), .R(1'b0), .CE(1'b1), .D(nextInActive ? colorIn[11] : 1'b0), .Q(colorOut[11]));

    
    
    
    
    
endmodule
