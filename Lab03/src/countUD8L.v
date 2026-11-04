module countUD8L
   (input clk,
    input reset,
    input up,
    input dw,
    input ld,
    input [7:0] Din,
    output utc,
    output dtc,
    output [7:0] Q
    );
    
// UTC, 1 when Q=11111111
	assign utc = &Q;
// DTC, 1 when Q=00000000
	assign dtc = ~|Q;
	
// Internal logics
    //CE for FF's: ld | (up^dw)
        //replaced with .CE(ld | (up & ~dw) | (dw & ~up)), learned from D below
    
    //D for FF's: (ld&(Din)) 8BitSum(Q_current,1) 
    //D for FF's: ({8{ld}}&Din) | (~{8{ld}}&up&sumQ) | (~{8{ld}}&dw&subQ)) 
                // first attempt, messed up bit lengths: ({8{ld}}&Din) | ((~{8{ld}}&{8{up}}&sumQ) ^ (~{8{ld}}&{8{dw}}&subQ))
                // fixed xor to be a ~b or ~a b, as well as bit length sizing
// Internal incrementer (+1)
    wire [7:0] sumQ;
    adder8 incrementUp(
        .A(Q),
        .B(8'b00000001),
        .cin(1'b0),
        .s(sumQ)
    );
        
    // Internal decrementer (-1 using two's complement 8'hFF and cin = 0)
    wire [7:0] subQ;
    adder8 incrementDown(
        .A(Q),
        .B(8'hFF),
        .cin(1'b0),
        .s(subQ)
    );
    
    // FF's
    FDRE #(.INIT(1'b0)) FF_0 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[0]) | (~ld & (up & ~dw) & sumQ[0]) | (~ld & (dw & ~up) & subQ[0])), .Q(Q[0]));
    FDRE #(.INIT(1'b0)) FF_1 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[1]) | (~ld & (up & ~dw) & sumQ[1]) | (~ld & (dw & ~up) & subQ[1])), .Q(Q[1]));
    FDRE #(.INIT(1'b0)) FF_2 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[2]) | (~ld & (up & ~dw) & sumQ[2]) | (~ld & (dw & ~up) & subQ[2])), .Q(Q[2]));
    FDRE #(.INIT(1'b0)) FF_3 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[3]) | (~ld & (up & ~dw) & sumQ[3]) | (~ld & (dw & ~up) & subQ[3])), .Q(Q[3]));
    FDRE #(.INIT(1'b0)) FF_4 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[4]) | (~ld & (up & ~dw) & sumQ[4]) | (~ld & (dw & ~up) & subQ[4])), .Q(Q[4]));
    FDRE #(.INIT(1'b0)) FF_5 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[5]) | (~ld & (up & ~dw) & sumQ[5]) | (~ld & (dw & ~up) & subQ[5])), .Q(Q[5]));
    FDRE #(.INIT(1'b0)) FF_6 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[6]) | (~ld & (up & ~dw) & sumQ[6]) | (~ld & (dw & ~up) & subQ[6])), .Q(Q[6]));
    FDRE #(.INIT(1'b0)) FF_7 (.C(clk), .CE(ld | (up & ~dw) | (dw & ~up)), .R(reset), .D((ld & Din[7]) | (~ld & (up & ~dw) & sumQ[7]) | (~ld & (dw & ~up) & subQ[7])), .Q(Q[7]));    
    
endmodule
