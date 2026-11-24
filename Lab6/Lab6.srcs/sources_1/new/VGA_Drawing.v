`timescale 1ns / 1ps


//not syncronous, just gives conditional value that the VGA_Timing then syncronizses
module VGA_Drawing(
    input clk,
    input [9:0] nextXPos, nextYPos, playerXPos, appleYPos, 
    input [1:0] appleColor,
    input appleVisible,
    output [11:0] colorToScreen //first 4 bits are red, then green, then last 4 are blue
    );
    
// values to prevent magic numbers
    wire [9:0] visibleScreenWidth, visibleScreenHeight;
    assign visibleScreenWidth = 10'd639; //starting at 0
    assign visibleScreenHeight = 10'd479; //starting at 0

    
// Hard coding border
    //border is 8 pixels wide all around
    wire isBorder; // says if pixel location is in border
    // left side is 0-7, right side is 632-639
    // top side is 0-7, botom side is 472-479
    // dont need to worry about going off visible section, VGA_Timing does that already
    assign isBorder = (nextXPos <= 7) | (nextXPos >= 632) | (nextYPos <=7 ) | (nextYPos >=472);
    
    
    
    
// final color for pixel, taking in all info
    assign colorToScreen = isBorder ? 12'h00F : 12'hFB5; // checks if in border, then sets color to red if yes, if not it checks...
                        

    
    
    
    
    
    
    
    
    
    
    
endmodule
