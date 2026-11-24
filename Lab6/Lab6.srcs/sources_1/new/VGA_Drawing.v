`timescale 1ns / 1ps


//not syncronous, just gives conditional value that the VGA_Timing then syncronizses
module VGA_Drawing(
    input clk,
    input [9:0] nextXPos, nextYPos, playerXPos, appleYPos, currentYPos,
    input [1:0] appleColor,
    input appleVisible,
    output [11:0] colorToScreen, //first 4 bits are red, then green, then last 4 are blue
    
    input [9:0] visibleScreenWidth, visibleScreenHeight, //start at 1, not 0
    input [3:0] playerSize, borderWidth, groundHeight
    );
    

    
// Hard coding border
    //border is 8 pixels wide all around
    wire isBorder; // says if pixel location is in border
    // left side is 0-7, right side is 632-639
    // top side is 0-7, botom side is 472-479
    // dont need to worry about going off visible section, VGA_Timing does that already
    assign isBorder = (nextXPos < borderWidth) | (nextXPos >= visibleScreenWidth - borderWidth) | (nextYPos < borderWidth ) | (nextYPos >= visibleScreenHeight - borderWidth);
    
// Hard coding ground
    wire isGround;
    assign isGround = (nextYPos >= visibleScreenHeight - groundHeight - borderWidth); //only cares about the y value, x spans full screen so no need to check   
    
    
// drawing out player
    wire [9:0] playerY; //padding an extra bit incase this goes over the 4 bit limit, since none of this is constrained
    assign playerY = visibleScreenHeight - (borderWidth + groundHeight + playerSize);
    wire isPlayer;
    assign isPlayer = (nextYPos >= playerY) & (nextYPos < playerY + playerSize) & //checks that Y position is correct
                      (nextXPos >= playerXPos) & (nextXPos < playerXPos + playerSize); //checks that X position is correct
    
// final color for pixel, taking in all info
    assign colorToScreen = isBorder ? 12'h00F : // checks if in border, if yes, set color to red
                           isGround ? 12'h0F0 :  //if not in border, checks if in ground, if yes, set color to light green
                           isPlayer ? 12'h0FF : 12'h000; // if not in ground, checks if player, if yes, set color to yellow

    
    
    
    
    
    
    
    
    
    
    
endmodule
