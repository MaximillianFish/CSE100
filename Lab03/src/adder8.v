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

`timescale 1ns / 1ps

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


module adder8(
    input [7:0] A,
    input [7:0] B,
    input cin,
    output [7:0] s,
    output ovfl,
    output cout
);

    wire [8:1] FA_Cout;
    wire [7:0] FA_Sout;
    wire [7:0] FA_ovfl;

    fullAdder1 FA1 (.a(A[0]), .b(B[0]), .cin(cin),     .cout(FA_Cout[1]), .s(FA_Sout[0]), .ovfl(FA_ovfl[0]));
    fullAdder1 FA2 (.a(A[1]), .b(B[1]), .cin(FA_Cout[1]), .cout(FA_Cout[2]), .s(FA_Sout[1]), .ovfl(FA_ovfl[1]));
    fullAdder1 FA3 (.a(A[2]), .b(B[2]), .cin(FA_Cout[2]), .cout(FA_Cout[3]), .s(FA_Sout[2]), .ovfl(FA_ovfl[2]));
    fullAdder1 FA4 (.a(A[3]), .b(B[3]), .cin(FA_Cout[3]), .cout(FA_Cout[4]), .s(FA_Sout[3]), .ovfl(FA_ovfl[3]));
    fullAdder1 FA5 (.a(A[4]), .b(B[4]), .cin(FA_Cout[4]), .cout(FA_Cout[5]), .s(FA_Sout[4]), .ovfl(FA_ovfl[4]));
    fullAdder1 FA6 (.a(A[5]), .b(B[5]), .cin(FA_Cout[5]), .cout(FA_Cout[6]), .s(FA_Sout[5]), .ovfl(FA_ovfl[5]));
    fullAdder1 FA7 (.a(A[6]), .b(B[6]), .cin(FA_Cout[6]), .cout(FA_Cout[7]), .s(FA_Sout[6]), .ovfl(FA_ovfl[6]));
    fullAdder1 FA8 (.a(A[7]), .b(B[7]), .cin(FA_Cout[7]), .cout(FA_Cout[8]), .s(FA_Sout[7]), .ovfl(FA_ovfl[7]));

    assign ovfl = FA_Cout[7] ^ FA_Cout[8];
    assign cout = FA_Cout[8];
    assign s = FA_Sout;

endmodule

