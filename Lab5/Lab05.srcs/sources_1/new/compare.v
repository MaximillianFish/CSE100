`timescale 1ns / 1ps

module compare(
    input [5:0] A,
    input [5:0] B,
    output A_gt_B, // High when A > B
    output A_lt_B // High when A < B
    );

// internal wires
    wire [5:0] subOut;
    wire equal;
    wire ovfl;
    wire cout;
    
// internal logic
    // using 2's compliment to subtract via addition
    adder6 AsubB(
        .A(A),
        .B(~B),
        .cin(1'b1),
        .s(subOut),
        .ovfl(ovfl),
        .cout(cout));     
    
    // setting internal and output values
    assign equal = ~(|subOut);
    assign A_lt_B = ~cout & ~equal;
    assign A_gt_B = cout & ~equal;


endmodule