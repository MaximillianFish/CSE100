`timescale 1ns / 1ps

module top(
    input btnU, btnC, btnR, btnL, btnD, clkin, 
    input [15:0] sw,
    output [3:0] an,
    output [6:0] seg,
    output dp,
    output [15:0] led,
    output Hsync, Vsync,
    output [3:0] vgaBlue,
    output [3:0] vgaGreen,
    output [3:0] vgaRed);
    
// All of the major varaibles
    //wire 
    wire [3:0] playerSize, borderWidth, groundHeight, appleSize;
    wire [9:0] visibleScreenWidth, visibleScreenHeight;
    
    assign borderWidth = 4'd8; //width of borders
    assign groundHeight = 4'd12; //height of ground above border
    assign playerSize = 4'd10; //size of player square
    assign visibleScreenWidth = 12'd640;
    assign visibleScreenHeight = 12'd480;
    assign appleSize = 4'd10;
    
    //wires/buses that need to be above the first time they are called
    wire [9:0] playerXPos, appleYPos, appleXPos;
    wire [7:0] appleRipeness;
    wire appleVisible;
    assign appleXPos = 10'd230;
    


    
    
// VGAclks as described by the manual
    wire clk, digsel;
    //clk is now 25Mhz
    //digsel is only for ringcounter
    labVGA_clks not_so_slow (.clkin(clkin), .greset(btnU), .clk(clk), .digsel(digsel));
    
 
// FULL VGA DISPLAY    
        wire [9:0] currentX, currentY, nextX, nextY;
        wire [11:0] currentPixelColor, colorToScreen;
        wire inActive, frameStart;
        
    // VGA_timing
        VGA_Timing VGA_Timing(
            .clk(clk),
            .colorIn(colorToScreen), //temporarly constant for testing sake
            .currentV(currentY),
            .currentH(currentX),
            .VNext(nextY),
            .HNext(nextX),
            .HSync(Hsync),
            .VSync(Vsync),
            .inActive(inActive),
            .frameStart(frameStart),
            .colorOut(currentPixelColor));
            
        //Breaking currentPixelColor down to the RGB busses
        assign vgaRed = currentPixelColor[3:0]; //first 4 bits
        assign vgaGreen = currentPixelColor[7:4]; // middle 4 bits
        assign vgaBlue = currentPixelColor[11:8]; //last 4 bits
        
        
    // VGA_Drawing
        VGA_Drawing Drawing(
        .clk(clk),
        .nextXPos(nextX), 
        .nextYPos(nextY),
        .playerXPos(playerXPos),
        .currentYPos(currentY),
        .borderWidth(borderWidth),
        .groundHeight(groundHeight),
        .appleXPos(appleXPos),
        .appleYPos(appleYPos),
        .appleRipeness(appleRipeness),
        .appleVisible(appleVisible),
        .colorToScreen(colorToScreen),
        .visibleScreenWidth(visibleScreenWidth),
        .visibleScreenHeight(visibleScreenHeight),
        .playerSize(playerSize),
        .appleSize(appleSize)); 
    


// player    
    player player(
        .clk(clk), 
        .btnL(btnL),
        .btnR(1'b1),
        .frameStart(frameStart),
        .gameStatus(2'b01),
        .playerXPos(playerXPos),
        .visibleScreenWidth(visibleScreenWidth),
        .borderWidth(borderWidth),
        .playerSize(playerSize)
        );
    
// one apple
    apple apple0(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(btnD),
        .gameStatus(2'b01),
        .playerXPos(playerXPos), 
        .appleXPos(10'd230),
        .appleYPos(appleYPos), 
        .ripeness(appleRipeness),
        .visible(appleVisible)
//        .caught(), 
//        .hitGround()
    );
    
    
    
    
    
    
    
    
    
    
    
    
endmodule