`timescale 1ns / 1ps


module Input_Latch(
    input  clk,
    input  clear, //round not started. holds the latch reset so FF's stay in INIT phase
    input  in_guess, // window to press select is open
    input  press, // 1 clk pulse wide. this is the players Select button edge
    input  sw, // higher switch for player
    output pressed, // player answered this round
    output higher // playrs answer. Only when pressed is high
);

// checking if player answered. Latches the answer if yes
// value survives the screen flashing and the score update.
    FDRE #(.INIT(1'b0)) pressed_ff (.C(clk), .CE(1'b1), .R(clear), .D( (pressed | (press & in_guess)) ), .Q(pressed));


// checks what their answer was. Only caught on the first press of the round. Thats what the ~pressed in CE does
    FDRE #(.INIT(1'b0)) higher_ff ( .C(clk), .CE(press & in_guess & ~pressed), .R(clear), .D(sw), .Q(higher));

endmodule