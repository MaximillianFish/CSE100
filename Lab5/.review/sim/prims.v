`timescale 1ns/1ps
// Minimal iverilog models of the Xilinx primitives used by the design.
// FDRE: sync reset, clock enable, INIT at configuration.
module FDRE #(parameter INIT = 1'b0) (
    input  C,
    input  CE,
    input  R,
    input  D,
    output reg Q
);
    initial Q = INIT;
    always @(posedge C)
        if (R)      Q <= 1'b0;
        else if (CE) Q <= D;
endmodule

// Behavioural stand-in for the course qsec_clks: clk = clkin, and qsec/digsel
// are one clk wide every 16 clocks (same as the real block under XILINX_SIMULATOR).
module qsec_clks(
    input  clkin,
    input  greset,
    output clk,
    output digsel,
    output qsec
);
    reg [3:0] cnt;
    initial cnt = 4'h0;
    always @(posedge clkin)
        if (greset) cnt <= 4'h0;
        else        cnt <= cnt + 4'h1;

    assign clk    = clkin;
    assign digsel = (cnt == 4'hF);
    assign qsec   = (cnt == 4'hF);
endmodule
