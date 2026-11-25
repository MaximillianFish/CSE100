`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2026 08:55:08 PM
// Design Name: 
// Module Name: hex7seg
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


module hex7seg(
    input [1:0] gameStatus,
    input [3:0] N,
    output [6:0] Seg,
    output dp
    );

// Segments tied to logic

    //setting segmenet A to logic function
    assign Seg[0] = (~N[3]&~N[2]&~N[1]&N[0])|(~N[3]&N[2]&~N[1]&~N[0])|(N[3]&~N[2]&N[1]&N[0])|(N[3]&N[2]&~N[1]&N[0]);
    
    //setting segmenet B to logic function
    assign Seg[1] = (~N[3]&N[2]&~N[1]&N[0])|(~N[3]&N[2]&N[1]&~N[0])|(N[3]&~N[2]&N[1]&N[0])|(N[3]&N[2]&~N[1]&~N[0])|(N[3]&N[2]&N[1]&~N[0])|(N[3]&N[2]&N[1]&N[0]);
    
    //C to logic function
    assign Seg[2] = (~N[3]&~N[2]&N[1]&~N[0])|(N[3]&N[2]&~N[1]&~N[0])|(N[3]&N[2]&N[1]&~N[0])|(N[3]&N[2]&N[1]&N[0]);
    
    //D to logic function
    assign Seg[3] = (~N[3]&~N[2]&~N[1]&N[0])|(~N[3]&N[2]&~N[1]&~N[0])|(~N[3]&N[2]&N[1]&N[0])|(N[3]&~N[2]&N[1]&~N[0])|(N[3]&N[2]&N[1]&N[0]);
    
    //E to logic function
    assign Seg[4] = (~N[3]&~N[2]&~N[1]&N[0])|(~N[3]&~N[2]&N[1]&N[0])|(~N[3]&N[2]&~N[1]&~N[0])|(~N[3]&N[2]&~N[1]&N[0])|(~N[3]&N[2]&N[1]&N[0])|(N[3]&~N[2]&~N[1]&N[0]);
    
    //F to logic function
    assign Seg[5] = (~N[3]&~N[2]&~N[1]&N[0])|(~N[3]&~N[2]&N[1]&~N[0])|(~N[3]&~N[2]&N[1]&N[0])|(~N[3]&N[2]&N[1]&N[0])|(N[3]&N[2]&~N[1]&N[0]);
    
    //G to logic function
    assign Seg[6] = (N[3]&N[2]&~N[1]&~N[0])|(~N[3]&N[2]&N[1]&N[0])|(~N[3]&~N[2]&~N[1]&~N[0])|(~N[3]&~N[2]&~N[1]&N[0]);

    assign dp = (gameStatus == 2'b10) ? 1'b0 : 1'b1; //checking if in dead state. Active Low

endmodule












