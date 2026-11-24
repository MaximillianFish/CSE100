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
    wire [3:0] playerSize, borderWidth, groundHeight;
    wire [9:0] visibleScreenWidth, visibleScreenHeight;
    
    assign borderWidth = 4'd8; //width of borders
    assign groundHeight = 4'd12; //height of ground above border
    assign playerSize = 4'd10; //size of player square
    assign visibleScreenWidth = 12'd640;
    assign visibleScreenHeight = 12'd480;
    
    //wires/buses that need to be above the first time they are called
    wire [9:0] playerXPos;
    


    
    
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
    //    .appleYPos(appleYPos), 
    //    .appleColor(appleColor),
    //    .appleVisible(appleVisible),
        .colorToScreen(colorToScreen),
        .visibleScreenWidth(visibleScreenWidth),
        .visibleScreenHeight(visibleScreenHeight),
        .playerSize(playerSize)); 
    


// player    
    player player(
        .clk(clk), 
        .btnL(btnL),
        .btnR(btnR),
        .frameStart(frameStart),
        //input [1:0] gameStatus,
        .gameStatus(2'b00),
        .playerXPos(playerXPos),
        .visibleScreenWidth(visibleScreenWidth),
        .borderWidth(borderWidth),
        .playerSize(playerSize)
        );
    
    
    
    
    
    
    
    
    
    
    
    
    
endmodule