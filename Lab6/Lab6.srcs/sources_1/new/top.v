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
    wire [1:0] gameStatus;
    wire [3:0] playerSize, borderWidth, groundHeight, appleSize;
    wire [9:0] visibleScreenWidth, visibleScreenHeight;
    wire clk, digsel, frameStart, appleCaught, appleHitGround;
    
    assign borderWidth = 4'd8; //width of borders
    assign groundHeight = 4'd12; //height of ground above border
    assign playerSize = 4'd10; //size of player square
    assign visibleScreenWidth = 12'd640;
    assign visibleScreenHeight = 12'd480;
    assign appleSize = 4'd10;
    
    //wires/buses that need to be above the first time they are called
    wire [9:0] playerXPos;
    wire [7:0] appleRipeness, startFall, score;
    wire appleVisible;
    wire [2:0] lives;
    
    
        //two rows, offset from eachother
    wire [9:0] appleRowTop, appleRowBottom;
    wire [9:0] leftApple, middleLeftApple, middleRightApple, rightApple;
    wire [9:0] appleRowXOffset;
    
    wire [9:0] appleYPos;

    
    //y positions of apples starting locations
    assign appleRowTop = 10'd260;
    assign appleRowBottom = 10'd190;
    //x positions of apples starting locations 
    assign leftApple = 10'd110;
    assign middleLeftApple = 10'd170;
    assign middleRightApple = 10'd240;
    assign rightApple = 10'd300;
    assign appleRowXOffset = 10'd60;

// Clock, used for everything. VGAclks as described by the manual
    //clk is now 25Mhz
    //digsel is only for ringcounter
    labVGA_clks not_so_slow (.clkin(clkin), .greset(btnU), .clk(clk), .digsel(digsel));

// hex7seg only displays in decimal though
    sevenSegDisplay display(
        .clk(clk), 
        .digsel(digsel),
        .gameStatus(gameStatus), 
        .score(score),
        .an(an), 
        .seg(seg), 
        .dp(dp)
    );
    

//Picker for the apples, just lab4's LFSR with the speed restricted to once per frame, not full 25MHz
    wire [7:0] picked;
    picker picker(
        .clk(clk), 
        .frameStart(frameStart),
        .picked(picked)
        );


// FSM running a lot of the timing for the game mechanics
    FSM FSM(
        .clk(clk),
        .btnC(btnC),
        .frameStart(frameStart),
        .lives(lives), // TIE THIS INTO SCOREBOARD WHEN FINISHED
        .picked(picked),
        .gameStatus(gameStatus),
        .startFall(startFall) //TIE THIS TO THE 8 APPLES BELOW WHEN THEY ARE PRESENT
    );
    
// scoreBoard, keeps track of lives and player score
    scoreBoard scoreBoard(
        .clk(clk),
        .appleHitGround(appleHitGround), 
        .appleCaught(appleCaught),
        .lives(lives),
        .score(score),
        .frameStart(frameStart)
        );
    
 
// FULL VGA DISPLAY    
        wire [9:0] currentX, currentY, nextX, nextY;
        wire [11:0] currentPixelColor, colorToScreen;
        wire inActive;
        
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
        .appleXPos(leftApple), // changing to bigger bus with all the apples later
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
        .btnR(btnR),
        .frameStart(frameStart),
        .gameStatus(gameStatus),
        .playerXPos(playerXPos),
        .visibleScreenWidth(visibleScreenWidth),
        .borderWidth(borderWidth),
        .playerSize(playerSize)
        );
    
// all 8 apples
    //moved all above temporarily while sorting out layout for file
//    //two rows, offset from eachother
//    wire [9:0] appleRowTop, appleRowBottom;
//    wire [9:0] leftApple, middleLeftApple, middleRightApple, rightApple;
//    wire [9:0] appleRowXOffset;
    
//    wire [9:0] appleYPos;

    
//    //y positions of apples starting locations
//    assign appleRowTop = 10'd260;
//    assign appleRowBottom = 10'd190;
//    //x positions of apples starting locations 
//    assign leftApple = 10'd110;
//    assign middleLeftApple = 10'd170;
//    assign middleRightApple = 10'd240;
//    assign rightApple = 10'd300;
//    assign appleRowXOffset = 10'd60;
    
    
    //apples themselves
    apple apple0(
        .clk(clk), 
        .frameStart(frameStart), 
//        .startFall(btnD), // set to .startFall(startFall[0]) after TA demo
        .startFall(startFall[0]),
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(leftApple),
        .appleStartYPos(appleRowTop),
        .appleYPos(appleYPos), 
        .ripeness(appleRipeness),
        .visible(appleVisible),
        .caught(appleCaught), 
        .hitGround(appleHitGround));
        
        //ripeness, visible, appleYPos, caught, hitGround all need to be unique to each apple. 
//    apple apple1(
//        .clk(clk), 
//        .frameStart(frameStart), 
//        .startFall(btnD),
//        .gameStatus(2'b01), //fill with actual game status from FSM later
//        .playerXPos(playerXPos), 
//        .appleXPos(middleLeftApple),
//        .appleStartYPos(appleRowTop),
//        .appleYPos(appleYPos), 
//        .ripeness(appleRipeness),
//        .visible(appleVisible),
//        .caught(), 
//        .hitGround());
    
    
    
    
    
    
    
    
    
    
    
    
endmodule