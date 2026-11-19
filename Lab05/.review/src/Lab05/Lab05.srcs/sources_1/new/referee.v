`timescale 1ns / 1ps


//Handles the winning conditions for the two players

module referee(
    input  [5:0] T,
    input  [5:0] R,
    input pressedL, // left player pressed Select durring round
    input higherL,  // left player's Higher, latched at their press
    input pressedR, // same for right
    input higherR, // same for right
    output winL, // left gains a point
    output loseL, // left loses a point
    output winR, // right gains point
    output loseR, //right lose point
    output correctL, // for the LED pattern: correct flashes win even on a tie
    output correctR
);

// ################ R vs T comparison #######################
// Compare T against R one time
// compare reports
    wire T_gt_R; // high when T > R  (R is lower value)
    wire T_lt_R;  // high when T < R  (so R is higher value)

    // compare(A=T, B=R): A_gt_B = T>R, A_lt_B = T<R.
    // When T == R both outputs are low, which makes "equal" nobody's win. Same system as Lab4, basically just took the same logic and code
    compare cmp (
        .A(T),
        .B(R),
        .A_gt_B(T_gt_R),
        .A_lt_B(T_lt_R));


// ########################## per player correctness ##########
    //players are correct when they press their buttons and the switch is in the right position
    assign correctL = pressedL & (higherL ? T_lt_R : T_gt_R);
    assign correctR = pressedR & (higherR ? T_lt_R : T_gt_R);

// ############ point awarding ############################
    // win when you are correct but other is not correct (didnt anaswer or answered wrong)
    assign winL  = correctL & ~(pressedR & correctR);
    assign winR  = correctR & ~(pressedL & correctL);
    // lose when you answer and the switch input was wrong. Dosent mater about other persons inputs
    assign loseL = pressedL & ~correctL;
    assign loseR = pressedR & ~correctR;
    
endmodule