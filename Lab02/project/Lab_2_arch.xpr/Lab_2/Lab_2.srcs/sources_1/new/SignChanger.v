`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/08/2026 09:57:33 AM
// Design Name: 
// Module Name: SignChanger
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


module SignChanger(
    input [7:0] A_i,
    input sign,
    output [7:0] D_o,
    output ovfl_o
);

wire [7:0] negA;
wire [7:0] One;
wire [7:0] AllOnes;
wire [7:0] tempA;
wire neg_ovfl;

assign One = 8'b1;
assign AllOnes = {8{One}};
assign tempA = A_i ^ AllOnes;

adder8 addingOne (.A_i(tempA) , .B_i(One) , .c_i(0) , .s_o(negA) , .ovfl_o(neg_ovfl));


mux8bit mux (.A_i(A_i) , .B_i(negA) , .Sel_i(sign), .C_o(D_o));

assign ovfl_o = sign & neg_ovfl;


endmodule
