`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/01/2026 02:05:11 AM
// Design Name: 
// Module Name: led_shifter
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


module led_shifter(
    input clk,
    input inp, // Value to shift in, left, or right.
    input shl, // Shift left, one bit per clock cycle
    input shr, // Shift right, one bit per clock cycle.
    input reset,
    output [15:0] Leds
);

// internal wires
    wire need_move;

// internal logic
    assign need_move = shl ^ shr;


// FF's. Mux each input for shift direction
    FDRE #(.INIT(1'b0)) FF_0  (.C(clk), .CE(need_move), .R(reset), .D(shl ? inp : FF_1.Q),  .Q(Leds[0]));
    FDRE #(.INIT(1'b0)) FF_1  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_0.Q : FF_2.Q),  .Q(Leds[1]));
    FDRE #(.INIT(1'b0)) FF_2  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_1.Q : FF_3.Q),  .Q(Leds[2]));
    FDRE #(.INIT(1'b0)) FF_3  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_2.Q : FF_4.Q),  .Q(Leds[3]));
    FDRE #(.INIT(1'b0)) FF_4  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_3.Q : FF_5.Q),  .Q(Leds[4]));
    FDRE #(.INIT(1'b0)) FF_5  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_4.Q : FF_6.Q),  .Q(Leds[5]));
    FDRE #(.INIT(1'b0)) FF_6  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_5.Q : FF_7.Q),  .Q(Leds[6]));
    FDRE #(.INIT(1'b0)) FF_7  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_6.Q : FF_8.Q),  .Q(Leds[7]));
    FDRE #(.INIT(1'b0)) FF_8  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_7.Q : FF_9.Q),  .Q(Leds[8]));
    FDRE #(.INIT(1'b0)) FF_9  (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_8.Q : FF_10.Q), .Q(Leds[9]));
    FDRE #(.INIT(1'b0)) FF_10 (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_9.Q : FF_11.Q), .Q(Leds[10]));
    FDRE #(.INIT(1'b0)) FF_11 (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_10.Q : FF_12.Q), .Q(Leds[11]));
    FDRE #(.INIT(1'b0)) FF_12 (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_11.Q : FF_13.Q), .Q(Leds[12]));
    FDRE #(.INIT(1'b0)) FF_13 (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_12.Q : FF_14.Q), .Q(Leds[13]));
    FDRE #(.INIT(1'b0)) FF_14 (.C(clk), .CE(need_move), .R(reset), .D(shl ? FF_13.Q : FF_15.Q), .Q(Leds[14]));
    FDRE #(.INIT(1'b0)) FF_15 (.C(clk), .CE(need_move), .R(reset), .D(shr ? inp : FF_14.Q),  .Q(Leds[15]));

endmodule
