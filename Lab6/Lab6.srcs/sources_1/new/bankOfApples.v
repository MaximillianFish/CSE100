`timescale 1ns / 1ps

module bankOfApples(
    input clk, frameStart,
    input [1:0] gameStatus,
    input [9:0] playerXPos,
    input [7:0] startFall, // one bit per apple, from FSM
    output [79:0] appleXBus, appleYBus, // 8 x 10
    output [63:0] appleRipenessBus, // 8 x 8
    output [7:0]  appleVisibleBus,
    output caught, hitGround
    );
    
    
//generals for the apples
    //two rows, offset from eachother
    wire [9:0] appleRowTop, appleRowBottom;
    wire [9:0] leftApple, middleLeftApple, middleRightApple, rightApple;
    wire [9:0] appleRowXOffset;

    //y positions of apples starting locations
    assign appleRowTop = 10'd260;
    assign appleRowBottom = 10'd190;
    //x positions of apples starting locations 
    assign leftApple = 10'd110;
    assign middleLeftApple = 10'd170;
    assign middleRightApple = 10'd240;
    assign rightApple = 10'd300;
    assign appleRowXOffset = 10'd40; //need to keep in mind adding this to the x pos to ensure it doesnt go over by 1 bit. with picked values its fine


// all of the individual apples
  // caught and hitGround are one wire per apple, then ORed together at the bottom
    wire caught0, caught1, caught2, caught3, caught4, caught5, caught6, caught7;
    wire hitGround0, hitGround1, hitGround2, hitGround3, hitGround4, hitGround5, hitGround6, hitGround7;


// all of the individual apples
    // top row apples
    apple apple0(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[0]),
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(leftApple), // gets assigned to appleXBus
        .appleStartYPos(appleRowTop),
        .appleYPos(appleYBus[9:0]), 
        .ripeness(appleRipenessBus[7:0]),
        .visible(appleVisibleBus[0]),
        .caught(caught0), 
        .hitGround(hitGround0));
        assign appleXBus[9:0] = leftApple;
 

    apple apple1(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[1]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(middleLeftApple), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowTop),
        .appleYPos(appleYBus[19:10]), // change per apple
        .ripeness(appleRipenessBus[15:8]), //change per apple
        .visible(appleVisibleBus[1]), //change per apple
        .caught(caught1), 
        .hitGround(hitGround1));
        assign appleXBus[19:10] = middleLeftApple; //change per apple


    apple apple2(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[2]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(middleRightApple), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowTop),
        .appleYPos(appleYBus[29:20]), // change per apple
        .ripeness(appleRipenessBus[23:16]), //change per apple
        .visible(appleVisibleBus[2]), //change per apple
        .caught(caught2), 
        .hitGround(hitGround2));
        assign appleXBus[29:20] = middleRightApple; //change per apple
        
        
    apple apple3(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[3]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(rightApple), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowTop),
        .appleYPos(appleYBus[39:30]), // change per apple
        .ripeness(appleRipenessBus[31:24]), //change per apple
        .visible(appleVisibleBus[3]), //change per apple
        .caught(caught3), 
        .hitGround(hitGround3));
        assign appleXBus[39:30] = rightApple; //change per apple
        
        
        
    // bottom row apples
    apple apple4(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[4]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(leftApple + appleRowXOffset), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowBottom),
        .appleYPos(appleYBus[49:40]), // change per apple
        .ripeness(appleRipenessBus[39:32]), //change per apple
        .visible(appleVisibleBus[4]), //change per apple
        .caught(caught4), 
        .hitGround(hitGround4));
        assign appleXBus[49:40] = leftApple + appleRowXOffset; //change per apple
        
    apple apple5(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[5]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(middleLeftApple + appleRowXOffset), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowBottom),
        .appleYPos(appleYBus[59:50]), // change per apple
        .ripeness(appleRipenessBus[47:40]), //change per apple
        .visible(appleVisibleBus[5]), //change per apple
        .caught(caught5), 
        .hitGround(hitGround5));
        assign appleXBus[59:50] = middleLeftApple + appleRowXOffset; //change per apple
        
        
    apple apple6(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[6]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(middleRightApple + appleRowXOffset), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowBottom),
        .appleYPos(appleYBus[69:60]), // change per apple
        .ripeness(appleRipenessBus[55:48]), //change per apple
        .visible(appleVisibleBus[6]), //change per apple
        .caught(caught6), 
        .hitGround(hitGround6));
        assign appleXBus[69:60] = middleRightApple + appleRowXOffset; //change per apple     


    apple apple7(
        .clk(clk), 
        .frameStart(frameStart), 
        .startFall(startFall[7]), // change per apple
        .gameStatus(gameStatus),
        .playerXPos(playerXPos), 
        .appleXPos(rightApple + appleRowXOffset), // change per apple, gets assigned to appleXBus
        .appleStartYPos(appleRowBottom),
        .appleYPos(appleYBus[79:70]), // change per apple
        .ripeness(appleRipenessBus[63:56]), //change per apple
        .visible(appleVisibleBus[7]), //change per apple
        .caught(caught7), 
        .hitGround(hitGround7));
        assign appleXBus[79:70] = rightApple + appleRowXOffset; //change per apple


// scoreboard cares about any, not indivudual so they get or'ed
    assign caught = caught0 | caught1 | caught2 | caught3 | caught4 | caught5 | caught6 | caught7;
    assign hitGround = hitGround0 | hitGround1 | hitGround2 | hitGround3 | hitGround4 | hitGround5 | hitGround6 | hitGround7;


endmodule
