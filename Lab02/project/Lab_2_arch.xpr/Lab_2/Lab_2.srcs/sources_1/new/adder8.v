`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2026 10:44:41 PM
// Design Name: 
// Module Name: adder8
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

module halfAdder1(
    input a_i,
    input b_i,
    output c_o,
    output s_o
);

assign c_o = a_i & b_i;
assign s_o = a_i ^ b_i;

endmodule



module fullAdder1(
    input a_i,
    input b_i,
    input c_i,
    output c_o,
    output s_o,
    output ovfl
);


wire HA1_Cout;
wire HA1_Sout;
wire HA2_Cout;
wire HA2_Sout;

halfAdder1 HA1 (.a_i(a_i), .b_i(b_i), .c_o(HA1_Cout), .s_o(HA1_Sout));
halfAdder1 HA2 (.a_i(HA1_Sout), .b_i(c_i), .c_o(HA2_Cout), .s_o(HA2_Sout));


assign c_o = HA1_Cout | HA2_Cout;
assign s_o = HA2_Sout;
assign ovfl = c_i ^ c_o;

endmodule



module adder8(
    input [7:0] A_i,
    input [7:0] B_i,
    input c_i,
    output [7:0] s_o,
    output ovfl_o,
    output c_out
    );
    
    
wire FA1_Cout;
wire FA1_Sout;
wire FA1_ovfl;

wire FA2_Cout;
wire FA2_Sout;
wire FA2_ovfl;

wire [8:1] FA_Cout;
wire [7:0] FA_Sout;
wire [7:0] FA_ovfl;


fullAdder1 FA1 (.a_i(A_i[0]) , .b_i(B_i[0]) , .c_i(c_i) , .c_o(FA_Cout[1]) , .s_o(FA_Sout[0]), .ovfl(FA_ovfl[0]));
fullAdder1 FA2 (.a_i(A_i[1]) , .b_i(B_i[1]) , .c_i(FA_Cout[1]) , .c_o(FA_Cout[2]) , .s_o(FA_Sout[1]), .ovfl(FA_ovfl[1]));
fullAdder1 FA3 (.a_i(A_i[2]) , .b_i(B_i[2]) , .c_i(FA_Cout[2]) , .c_o(FA_Cout[3]) , .s_o(FA_Sout[2]), .ovfl(FA_ovfl[2]));
fullAdder1 FA4 (.a_i(A_i[3]) , .b_i(B_i[3]) , .c_i(FA_Cout[3]) , .c_o(FA_Cout[4]) , .s_o(FA_Sout[3]), .ovfl(FA_ovfl[3]));
fullAdder1 FA5 (.a_i(A_i[4]) , .b_i(B_i[4]) , .c_i(FA_Cout[4]) , .c_o(FA_Cout[5]) , .s_o(FA_Sout[4]), .ovfl(FA_ovfl[4]));
fullAdder1 FA6 (.a_i(A_i[5]) , .b_i(B_i[5]) , .c_i(FA_Cout[5]) , .c_o(FA_Cout[6]) , .s_o(FA_Sout[5]), .ovfl(FA_ovfl[5]));
fullAdder1 FA7 (.a_i(A_i[6]) , .b_i(B_i[6]) , .c_i(FA_Cout[6]) , .c_o(FA_Cout[7]) , .s_o(FA_Sout[6]), .ovfl(FA_ovfl[6]));
fullAdder1 FA8 (.a_i(A_i[7]) , .b_i(B_i[7]) , .c_i(FA_Cout[7]) , .c_o(FA_Cout[8]) , .s_o(FA_Sout[7]), .ovfl(FA_ovfl[7]));

assign ovfl_o = FA_Cout[7] ^ FA_Cout[8];
assign c_out = FA_Cout[8];
assign s_o = FA_Sout;
    
    
endmodule

