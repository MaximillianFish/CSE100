`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2026 10:04:48 PM
// Design Name: 
// Module Name: mux8bit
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


module mux8bit(
    input [7:0] A_i,
    input [7:0] B_i,
    input Sel_i,
    output [7:0] C_o
    );

assign C_o = ({8{~Sel_i}} & A_i) | ({8{Sel_i}} & B_i);

// FIGURE OUT HOW TO MAKE C A OR B DEPENDING ON SEL
    
    
    
    
    
    
    
    
    
    
    
    
    
endmodule
