`timescale 1ns / 1ps


//handles the LEDs shwoing each players score

module score_display(
    input  clk,
    input  qsec, // 1 clk pulse, 4 times a second
    input  add, // 1 clk: gain a point (update and win)
    input  sub, // 1 clk: lose a point (update and lose)
    input  flash_start, // 1 clk: entering FLASH, resets the pattern registers
    input  flash_en, // high for the whole 4 secs of flash
    input  [1:0] mode, // {win, lose}: 10 win, 01 lose, 00 change nothign
    output [5:0] leds, // what this players 6 LEDs show
    output [5:0] points // raw score, also used for game_over in the top.v file
);

// ########################## score shifter ##########################
// Points only move on the single update cycle, never during the flash.
    wire [5:0] score_next;
    wire       score_ce;

    assign score_ce = add | sub;
    // add and sub can never both be high for the same player. the referee
    // gets them from correct and ~correct
    assign score_next = add ? {points[4:0], 1'b1} // gain: light the next LED
                     : sub ? {1'b0, points[5:1]} // lose: clear the top LED
                     : points;

    // 3 points at configuration. initial score of the game
    FDRE #(.INIT(1'b1)) p0 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[0]), .Q(points[0]));
    FDRE #(.INIT(1'b1)) p1 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[1]), .Q(points[1]));
    FDRE #(.INIT(1'b1)) p2 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[2]), .Q(points[2]));
    FDRE #(.INIT(1'b0)) p3 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[3]), .Q(points[3]));
    FDRE #(.INIT(1'b0)) p4 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[4]), .Q(points[4]));
    FDRE #(.INIT(1'b0)) p5 (.C(clk), .CE(score_ce), .R(1'b0), .D(score_next[5]), .Q(points[5]));



// ####################### win pattern ring ##########################
// Holds a single 0 (the unlit LED) and rotates it right every qsec.
// 8 bits so the pattern lasts exactly 2secs. ring[5:0] lines up with the LEDs. Not 6 or else it wouldnt work proplery in the 2 second timing window
// essentially implemented previous labs ring counter here. BUt with use of ? it is slightly simpler
    wire [7:0] ring;
    wire [7:0] ring_next;
    wire ring_ce;

    assign ring_next = flash_start ? 8'b01111111 // unlit starts off the top of the bar
                                   : {ring[0], ring[7:1]}; // rotate right, one step
    assign ring_ce   = flash_start | (flash_en & mode[1] & qsec);

    FDRE #(.INIT(1'b1)) r0 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[0]), .Q(ring[0]));
    FDRE #(.INIT(1'b1)) r1 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[1]), .Q(ring[1]));
    FDRE #(.INIT(1'b1)) r2 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[2]), .Q(ring[2]));
    FDRE #(.INIT(1'b1)) r3 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[3]), .Q(ring[3]));
    FDRE #(.INIT(1'b1)) r4 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[4]), .Q(ring[4]));
    FDRE #(.INIT(1'b1)) r5 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[5]), .Q(ring[5]));
    FDRE #(.INIT(1'b1)) r6 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[6]), .Q(ring[6]));
    FDRE #(.INIT(1'b0)) r7 (.C(clk), .CE(ring_ce), .R(1'b0), .D(ring_next[7]), .Q(ring[7]));



// ####################### lose pattern blink ########################
// The lit LEDs flash in unison: on for one qsec, off for one qsec.
    wire blink;
    wire blink_ce;

    assign blink_ce = flash_start | (flash_en & mode[0] & qsec);

    FDRE #(.INIT(1'b1)) blink_ff (.C(clk), .CE(blink_ce), .R(1'b0), .D(flash_start ? 1'b1 : ~blink), .Q(blink));



// ############################ output logic #########################
// Outside the flash the LEDs are the plain score. Inside the flash the pattern
// is ANDed with the score, so the hole only ever appears inside the lit bar.
    assign leds = flash_en
                ? (mode[1] ? (points & ring[5:0]) // win: one LED unlit, walking
                 : mode[0] ? (blink ? points : 6'b000000) // lose: whole bar blinks
                 : points) // no pattern (other player's side)
                : points;

endmodule
