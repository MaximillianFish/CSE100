`timescale 1ns / 1ps

module sevenSegDisplay(
    input clk, digsel,
    input [1:0] gameStatus,
    input [7:0] score, //top bits are 10's, bottom bits are 1's
    output [3:0] an,
    output [6:0] seg,
    output dp
);


//took display style from prev lab
    wire [3:0] ring, hexValue;
    wire [15:0] N;
    assign N = {4'h0, 4'h0, score[7:4], score[3:0]};
    
    
    ringCounter RC (
    .clk(clk), 
    .reset(1'b0), 
    .advance(digsel), 
    .Ring(ring));
    
    selector SEL (
    .Sel(ring), 
    .N(N), 
    .H(hexValue));

    hex7seg DISP(
    .gameStatus(gameStatus), 
    .N(hexValue), 
    .Seg(seg), 
    .dp(dp));
    
    assign an = ~ring;

//    hex7seg tensSeg(
//    .gameStatus(gameStatus),
//    .N(score[7:4]),
//    .Seg(seg),
//    .dp(dp)
//    );
    
//    hex7seg onesSeg(
//    .gameStatus(gameStatus),
//    .N(score[3:0]),
//    .Seg(seg),
//    .dp(dp)
//    );




endmodule
