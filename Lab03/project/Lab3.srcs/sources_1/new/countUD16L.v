`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/20/2026 02:13:18 AM
// Design Name: 
// Module Name: countUD16L
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module countUD16L(
input clk,
input reset,
input up,
input dw,
input ld,
input [15:0] Din,
output [15:0] Q,
output utc,
output dtc
);

// internal wires
    wire lower_utc;
    wire lower_dtc;
    wire upper_utc;
    wire upper_dtc;
    wire [7:0] upper_Q;
    wire [7:0] lower_Q;
    
// two 8 bit counters
countUD8L lower8 (.clk(clk), .reset(reset), .up(up), .dw(dw), .ld(ld), .Din(Din[7:0]), .utc(lower_utc), .dtc(lower_dtc), .Q(lower_Q));
countUD8L upper8 (.clk(clk), .reset(reset), .up(up & lower_utc), .dw(dw & lower_dtc), .ld(ld), .Din(Din[15:8]), .utc(upper_utc), .dtc(upper_dtc), .Q(upper_Q));


// excess logic
    assign utc = lower_utc & upper_utc;
    assign dtc = lower_dtc & upper_dtc;
    assign Q = {upper_Q, lower_Q};


endmodule
