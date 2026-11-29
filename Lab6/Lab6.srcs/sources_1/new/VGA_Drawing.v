`timescale 1ns / 1ps


//not syncronous, just gives conditional value that the VGA_Timing then syncronizses
module VGA_Drawing(
    input clk,
    input [9:0] nextXPos, nextYPos, playerXPos, currentYPos,
    input [79:0] appleXBus, appleYBus, // 8 x 10
    input [63:0] appleRipenessBus, // 8 x 8
    input [7:0] appleVisibleBus,
    output [11:0] colorToScreen, //first 4 bits are red, then green, then last 4 are blue
    
    input [9:0] visibleScreenWidth, visibleScreenHeight, //start at 1, not 0
    input [3:0] playerSize, borderWidth, groundHeight, appleSize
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
    
    
// Drawing apple
    // ripeness 0 = green, 240 = red
    
    // Drawing apple 0
    wire [3:0] appleRed0, appleGreen0;
    assign appleRed0 = appleRipenessBus[7:4]; //1111 then the 0000 as the LSB's are ignored
    assign appleGreen0 = ~appleRed0; //inverted appleRed
    wire [11:0] applePixelColor0;
    assign applePixelColor0 = {4'b0000, appleGreen0, appleRed0}; // BGR, mixes them so it transitions yellow at times

    wire isApple0;
    assign isApple0 = appleVisibleBus[0] & //must be in visible state, not mid flash
                      (nextYPos >= appleYBus[9:0]) & (nextYPos < appleYBus[9:0] + appleSize) & //checking apple Y location
                      (nextXPos >= appleXBus[9:0]) & (nextXPos < appleXBus[9:0] + appleSize); //checking apple X location
    
  
    // Drawing apple 1
    wire [3:0] appleRed1, appleGreen1;
    assign appleRed1 = appleRipenessBus[15:12];
    assign appleGreen1 = ~appleRed1;
    wire [11:0] applePixelColor1;
    assign applePixelColor1 = {4'b0000, appleGreen1, appleRed1};

    wire isApple1;
    assign isApple1 = appleVisibleBus[1] &
                      (nextYPos >= appleYBus[19:10]) & (nextYPos < appleYBus[19:10] + appleSize) &
                      (nextXPos >= appleXBus[19:10]) & (nextXPos < appleXBus[19:10] + appleSize);


    // Drawing apple 2
    wire [3:0] appleRed2, appleGreen2;
    assign appleRed2 = appleRipenessBus[23:20];
    assign appleGreen2 = ~appleRed2;
    wire [11:0] applePixelColor2;
    assign applePixelColor2 = {4'b0000, appleGreen2, appleRed2};

    wire isApple2;
    assign isApple2 = appleVisibleBus[2] &
                      (nextYPos >= appleYBus[29:20]) & (nextYPos < appleYBus[29:20] + appleSize) &
                      (nextXPos >= appleXBus[29:20]) & (nextXPos < appleXBus[29:20] + appleSize);


    // Drawing apple 3
    wire [3:0] appleRed3, appleGreen3;
    assign appleRed3 = appleRipenessBus[31:28];
    assign appleGreen3 = ~appleRed3;
    wire [11:0] applePixelColor3;
    assign applePixelColor3 = {4'b0000, appleGreen3, appleRed3};

    wire isApple3;
    assign isApple3 = appleVisibleBus[3] &
                      (nextYPos >= appleYBus[39:30]) & (nextYPos < appleYBus[39:30] + appleSize) &
                      (nextXPos >= appleXBus[39:30]) & (nextXPos < appleXBus[39:30] + appleSize);


    // Drawing apple 4
    wire [3:0] appleRed4, appleGreen4;
    assign appleRed4 = appleRipenessBus[39:36];
    assign appleGreen4 = ~appleRed4;
    wire [11:0] applePixelColor4;
    assign applePixelColor4 = {4'b0000, appleGreen4, appleRed4};

    wire isApple4;
    assign isApple4 = appleVisibleBus[4] &
                      (nextYPos >= appleYBus[49:40]) & (nextYPos < appleYBus[49:40] + appleSize) &
                      (nextXPos >= appleXBus[49:40]) & (nextXPos < appleXBus[49:40] + appleSize);


    // Drawing apple 5
    wire [3:0] appleRed5, appleGreen5;
    assign appleRed5 = appleRipenessBus[47:44];
    assign appleGreen5 = ~appleRed5;
    wire [11:0] applePixelColor5;
    assign applePixelColor5 = {4'b0000, appleGreen5, appleRed5};

    wire isApple5;
    assign isApple5 = appleVisibleBus[5] &
                      (nextYPos >= appleYBus[59:50]) & (nextYPos < appleYBus[59:50] + appleSize) &
                      (nextXPos >= appleXBus[59:50]) & (nextXPos < appleXBus[59:50] + appleSize);


    // Drawing apple 6
    wire [3:0] appleRed6, appleGreen6;
    assign appleRed6 = appleRipenessBus[55:52];
    assign appleGreen6 = ~appleRed6;
    wire [11:0] applePixelColor6;
    assign applePixelColor6 = {4'b0000, appleGreen6, appleRed6};

    wire isApple6;
    assign isApple6 = appleVisibleBus[6] &
                      (nextYPos >= appleYBus[69:60]) & (nextYPos < appleYBus[69:60] + appleSize) &
                      (nextXPos >= appleXBus[69:60]) & (nextXPos < appleXBus[69:60] + appleSize);


    // Drawing apple 7
    wire [3:0] appleRed7, appleGreen7;
    assign appleRed7 = appleRipenessBus[63:60];
    assign appleGreen7 = ~appleRed7;
    wire [11:0] applePixelColor7;
    assign applePixelColor7 = {4'b0000, appleGreen7, appleRed7};

    wire isApple7;
    assign isApple7 = appleVisibleBus[7] &
                      (nextYPos >= appleYBus[79:70]) & (nextYPos < appleYBus[79:70] + appleSize) &
                      (nextXPos >= appleXBus[79:70]) & (nextXPos < appleXBus[79:70] + appleSize);
    
    
    
// final color for pixel, taking in all info
    assign colorToScreen = isBorder ? 12'h00F : // checks if in border, if yes, set color to red
                           isGround ? 12'h0F0 : //if not in border, checks if in ground, if yes, set color to light green
                           isApple0 ? applePixelColor0 : // if apple then make apple colored
                           isApple1 ? applePixelColor1 :
                           isApple2 ? applePixelColor2 :
                           isApple3 ? applePixelColor3 :
                           isApple4 ? applePixelColor4 :
                           isApple5 ? applePixelColor5 :
                           isApple6 ? applePixelColor6 :
                           isApple7 ? applePixelColor7 :
                           isPlayer ? 12'h0FF : 12'h000; // if not in ground, checks if player, if yes, set color to yellow

    
    
    
endmodule
