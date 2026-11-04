`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 12:19:04 AM
// Design Name: 
// Module Name: Random_Number_Generator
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

module lfsr(
input clk,
input reset,
output [7:0] Lfsr
);  

// internal wires
wire XOR_Input;

// XOR input gate
assign XOR_Input = Lfsr[0] ^ Lfsr[5] ^ Lfsr[6] ^ Lfsr[7];
 


// FF's for number "creation"
FDRE #(.INIT(1'b1)) FF_0 (.C(clk), .CE(1'b1), .R(reset), .D(XOR_Input), .Q(Lfsr[0]));      
FDRE #(.INIT(1'b0)) FF_1 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[0]), .Q(Lfsr[1]));        
FDRE #(.INIT(1'b0)) FF_2 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[1]), .Q(Lfsr[2]));        
FDRE #(.INIT(1'b0)) FF_3 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[2]), .Q(Lfsr[3]));        
FDRE #(.INIT(1'b0)) FF_4 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[3]), .Q(Lfsr[4]));        
FDRE #(.INIT(1'b0)) FF_5 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[4]), .Q(Lfsr[5]));        
FDRE #(.INIT(1'b0)) FF_6 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[5]), .Q(Lfsr[6]));        
FDRE #(.INIT(1'b0)) FF_7 (.C(clk), .CE(1'b1), .R(reset), .D(Lfsr[6]), .Q(Lfsr[7]));                                                                                                       

endmodule

