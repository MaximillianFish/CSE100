`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/08/2026 10:40:11 AM
// Design Name: 
// Module Name: top_lab2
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


module top_lab2(
    input  [7:0] sw,
    input        btnU,
    input        btnR,
    input        clkin,
    output [6:0] seg,
    output       dp,
    output [3:0] an,
    output [7:0] led
    );

    wire [7:0] d; //SignChanger value
    wire ovfl; //SignChanger overflow
    wire dig_sel;
    wire [6:0] seg_lo; //screen for d[3:0]
    wire [6:0] seg_hi; //screen d[7:4]
    wire [7:0] seg_mux; //mux output

//switches to LEDs
    assign led = sw;

//SignChanger
    SignChanger sc (
        .A_i(sw),
        .sign(btnU),
        .D_o(d),
        .ovfl_o(ovfl)
    );

//two hex7seg. lower and upper
    hex7seg hex_lo (.N(d[3:0]), .Seg(seg_lo));
    hex7seg hex_hi (.N(d[7:4]), .Seg(seg_hi));

//digsel
    lab2_digsel digsel_inst (
        .clkin(clkin),
        .greset(btnR),
        .digsel(dig_sel)
    );

//mux combines the two displays into seg[6:0]
    mux8bit seg_mux_inst (
        .A_i({1'b1, seg_lo}),
        .B_i({1'b1, seg_hi}),
        .Sel_i(dig_sel),
        .C_o(seg_mux)
    );
    assign seg = seg_mux[6:0];

//screen segments left on
    assign an[0] = dig_sel; //right
    assign an[1] = ~dig_sel; //left
    assign an[2] = 1'b1;
    assign an[3] = 1'b1;

//dp overflow (active low so its not)
    assign dp = ~ovfl;

endmodule
