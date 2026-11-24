`timescale 1ns / 1ps

module picker(
    input clk, frameStart,
    output [7:0] picked
    );
    
// using lab 4's LFSR as the random number generator. But gating it to be only on frameStart so its not making 25 million decisions per second
    // internal wires
    wire XOR_Input;
    
    // XOR input gate
    assign XOR_Input = picked[0] ^ picked[5] ^ picked[6] ^ picked[7];
     
    
    
    // FF's for number "creation"
    FDRE #(.INIT(1'b1)) pickedFF_0 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & XOR_Input), .Q(picked[0]));
    FDRE #(.INIT(1'b0)) pickedFF_1 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[0]), .Q(picked[1]));
    FDRE #(.INIT(1'b0)) pickedFF_2 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[1]), .Q(picked[2]));
    FDRE #(.INIT(1'b0)) pickedFF_3 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[2]), .Q(picked[3]));
    FDRE #(.INIT(1'b0)) pickedFF_4 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[3]), .Q(picked[4]));
    FDRE #(.INIT(1'b0)) pickedFF_5 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[4]), .Q(picked[5]));
    FDRE #(.INIT(1'b0)) pickedFF_6 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[5]), .Q(picked[6]));
    FDRE #(.INIT(1'b0)) pickedFF_7 (.C(clk), .CE(1'b1), .R(reset), .D(frameStart & picked[6]), .Q(picked[7]));        
    
endmodule
