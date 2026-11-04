`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/08/2026 09:20:50 AM
// Design Name: 
// Module Name: AddSub8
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

module makeNegTwosComp(
    input [7:0] A_i,
    output [7:0] B_o
);


wire One;
wire [7:0] AllOnes;
wire [7:0] tempB;

assign One = 1;
assign AllOnes = {8{One}};
assign tempB = A_i ^ AllOnes;

//input [7:0] A_i,
//input [7:0] B_i,
//input c_i,
//output [7:0] s_o,
//output ovfl_o,
//output c_out
adder8 addingOne (.A_i(tempB) , .B_i(One) , .c_i(0) , .s_o(B_o));

endmodule


module AddSub8(
    input [7:0] A_i,
    input [7:0] B_i,
    input sub_i,
    output [7:0] S_o,
    output ovfl_o
    );
    
wire [7:0] negB;
makeNegTwosComp neg (.A_i(B_i) , .B_o(negB));

//input [7:0] A_i,
//input [7:0] B_i,
//input Sel_i,
//output [7:0] C_o
wire [7:0] bValue;
mux8bit mux (.A_i(B_i), .B_i(negB), .Sel_i(sub_i) , .C_o(bValue));


//    input [7:0] A_i,
//    input [7:0] B_i,
//    input c_i,
//    output [7:0] s_o,
//    output ovfl_o,
//    output c_out
wire adder_cOut;
adder8 adder (.A_i(A_i), .B_i(bValue), .c_i(0), .s_o(S_o) , .ovfl_o(ovfl_o) , .c_out(adder_cOut));





    
    
endmodule
