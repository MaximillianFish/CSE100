`timescale 1ns / 1ps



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
    wire [15:0] FF_Qs;

// internal logic
    assign need_move = shl ^ shr;


// FF's. Mux each input for shift direction
    FDRE #(.INIT(1'b0)) FF_0  (.C(clk), .CE(need_move), .R(reset), .D(shl ? inp : Leds[1]),  .Q(Leds[0]));
    FDRE #(.INIT(1'b0)) FF_1  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[0]: Leds[2]),  .Q(Leds[1]));
    FDRE #(.INIT(1'b0)) FF_2  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[1]: Leds[3]),  .Q(Leds[2]));
    FDRE #(.INIT(1'b0)) FF_3  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[2]: Leds[4]),  .Q(Leds[3]));
    FDRE #(.INIT(1'b0)) FF_4  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[3]: Leds[5]),  .Q(Leds[4]));
    FDRE #(.INIT(1'b0)) FF_5  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[4]: Leds[6]),  .Q(Leds[5]));
    FDRE #(.INIT(1'b0)) FF_6  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[5]: Leds[7]),  .Q(Leds[6]));
    FDRE #(.INIT(1'b0)) FF_7  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[6]: Leds[8]),  .Q(Leds[7]));
    FDRE #(.INIT(1'b0)) FF_8  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[7]: Leds[9]),  .Q(Leds[8]));
    FDRE #(.INIT(1'b0)) FF_9  (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[8]: Leds[10]), .Q(Leds[9]));
    FDRE #(.INIT(1'b0)) FF_10 (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[9]: Leds[11]), .Q(Leds[10]));
    FDRE #(.INIT(1'b0)) FF_11 (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[10] : Leds[12]), .Q(Leds[11]));
    FDRE #(.INIT(1'b0)) FF_12 (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[11] : Leds[13]), .Q(Leds[12]));
    FDRE #(.INIT(1'b0)) FF_13 (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[12] : Leds[14]), .Q(Leds[13]));
    FDRE #(.INIT(1'b0)) FF_14 (.C(clk), .CE(need_move), .R(reset), .D(shl ? Leds[13] : Leds[15]), .Q(Leds[14]));
    FDRE #(.INIT(1'b0)) FF_15 (.C(clk), .CE(need_move), .R(reset), .D(shr ? inp : Leds[14]),  .Q(Leds[15]));

endmodule
