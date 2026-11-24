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
//    .playerXPos(playerXPos),
//    .appleYPos(appleYPos), 
//    .appleColor(appleColor),
//    .appleVisible(appleVisible),
    .colorToScreen(colorToScreen));    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
endmodule