module ringCounter
  (input        clk,
   input        advance,
   input        reset,
   output [3:0] Ring
   );

//initial value for autograder
	//assign Ring = 4'b0001;
	
// internal wires
	wire [3:0] d;
 
// Forming 4 FF ring counter
	FDRE #(.INIT(1'b1)) Q0_FF (.C(clk), .R(reset), .CE(advance), .D(Ring[3]), .Q(Ring[0]));
	FDRE #(.INIT(1'b0)) Q1_FF (.C(clk), .R(reset), .CE(advance), .D(Ring[0]), .Q(Ring[1]));
	FDRE #(.INIT(1'b0)) Q2_FF (.C(clk), .R(reset), .CE(advance), .D(Ring[1]), .Q(Ring[2]));
	FDRE #(.INIT(1'b0)) Q3_FF (.C(clk), .R(reset), .CE(advance), .D(Ring[2]), .Q(Ring[3]));
   

endmodule
