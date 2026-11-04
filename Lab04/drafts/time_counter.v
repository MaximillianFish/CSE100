`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 05:33:18 PM
// Design Name: 
// Module Name: time_counter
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

module time_counter(
   input clk,
   input dec,
   input [5:0] Din,
   input ld,
   input reset,
   output [5:0] Count
);

// internal wires
wire [5:0] sumQ;
wire [5:0] subQ;

// internal decrementer (-1 using two's complement 6'h3F and cin = 0)
adder6 incrementDown(
   .A(Count),
   .B(6'h3F),
   .cin(1'b0),
   .s(subQ)
);

// FF's
FDRE #(.INIT(1'b0)) FF_0 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[0]) | (~ld & dec & subQ[0]) | (~ld & ~dec & Count[0])), .Q(Count[0]));
FDRE #(.INIT(1'b0)) FF_1 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[1]) | (~ld & dec & subQ[1]) | (~ld & ~dec & Count[1])), .Q(Count[1]));
FDRE #(.INIT(1'b0)) FF_2 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[2]) | (~ld & dec & subQ[2]) | (~ld & ~dec & Count[2])), .Q(Count[2]));
FDRE #(.INIT(1'b0)) FF_3 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[3]) | (~ld & dec & subQ[3]) | (~ld & ~dec & Count[3])), .Q(Count[3]));
FDRE #(.INIT(1'b0)) FF_4 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[4]) | (~ld & dec & subQ[4]) | (~ld & ~dec & Count[4])), .Q(Count[4]));
FDRE #(.INIT(1'b0)) FF_5 (.C(clk), .CE(ld | dec), .R(reset), .D((ld & Din[5]) | (~ld & dec & subQ[5]) | (~ld & ~dec & Count[5])), .Q(Count[5]));
endmodule













// adding adder6 here for auto grader
module halfAdder1(
    input a,
    input b,
    output cout,
    output s
);
    assign cout = a & b;
    assign s = a ^ b;
endmodule


module fullAdder1(
    input a,
    input b,
    input cin,
    output cout,
    output s,
    output ovfl
);

    wire HA1_Cout;
    wire HA1_Sout;
    wire HA2_Cout;
    wire HA2_Sout;
    halfAdder1 HA1 (.a(a), .b(b), .cout(HA1_Cout), .s(HA1_Sout));
    halfAdder1 HA2 (.a(HA1_Sout), .b(cin), .cout(HA2_Cout), .s(HA2_Sout));
    assign cout = HA1_Cout | HA2_Cout;
    assign s = HA2_Sout;
    assign ovfl = cin ^ cout;
endmodule


module adder6(
    input [5:0] A,
    input [5:0] B,
    input cin,
    output [5:0] s,
    output ovfl,
    output cout
);
// internal wires
    wire [6:1] FA_Cout;
    wire [5:0] FA_Sout;
    wire [5:0] FA_ovfl;
// FF's for adding
    fullAdder1 FA1 (.a(A[0]), .b(B[0]), .cin(cin),     .cout(FA_Cout[1]), .s(FA_Sout[0]), .ovfl(FA_ovfl[0]));
    fullAdder1 FA2 (.a(A[1]), .b(B[1]), .cin(FA_Cout[1]), .cout(FA_Cout[2]), .s(FA_Sout[1]), .ovfl(FA_ovfl[1]));
    fullAdder1 FA3 (.a(A[2]), .b(B[2]), .cin(FA_Cout[2]), .cout(FA_Cout[3]), .s(FA_Sout[2]), .ovfl(FA_ovfl[2]));
    fullAdder1 FA4 (.a(A[3]), .b(B[3]), .cin(FA_Cout[3]), .cout(FA_Cout[4]), .s(FA_Sout[3]), .ovfl(FA_ovfl[3]));
    fullAdder1 FA5 (.a(A[4]), .b(B[4]), .cin(FA_Cout[4]), .cout(FA_Cout[5]), .s(FA_Sout[4]), .ovfl(FA_ovfl[4]));
    fullAdder1 FA6 (.a(A[5]), .b(B[5]), .cin(FA_Cout[5]), .cout(FA_Cout[6]), .s(FA_Sout[5]), .ovfl(FA_ovfl[5]));

    assign ovfl = FA_Cout[5] ^ FA_Cout[6];
    assign cout = FA_Cout[6];
    assign s = FA_Sout;
endmodule