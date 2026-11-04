`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2026 05:29:29 PM
// Design Name: 
// Module Name: PreLab_Test_Bench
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


module PreLab_Test_Bench();
    reg clk, s, d;
    wire e, p;

   
    MsgChk testing(
        .clk(clk),
        .s(s),
        .d(d),
        .e(e),
        .p(p)
    );
    
// clock style used in pre-lab. And using initial since these are reg's
    initial begin
        clk = 1'b1;
        forever #20 clk = ~clk;
    end
    
//changing s and d with time
    initial begin    
        s = 1'b0;
        d = 1'b0;
        #2020;
        #0; //1
        s = 1'b0;
        d = 1'b0;
        #40; //2
        s=1'b1;
        d=1'b1;
        #40; //3
        s = 1'b0;
        d = 1'b1;
        #40; //4
        s=1'b0;
        d=1'b0;
        #40; //5
         s=1'b0;
        d=1'b0;
        #40; //6
        s=1'b1;
        d=1'b1;
        #40; //7
        s=1'b0;
        d=1'b1;
        #40; //8
        s=1'b1;
        d=1'b1;
        #40; //9
        s=1'b1;
        d=1'b1;
        #40; //10
        s=1'b0;
        d=1'b0;
        #40; //11
        s=1'b1;
        d=1'b1;
        #40; //12
        s=1'b0;
        d=1'b0;
        #40; //13
        s=1'b1;
        d=1'b1;
        #40; //14
        s=1'b0;
        d=1'b1;
        #40; //15
        s=1'b0;
        d=1'b0;
        #40; //16
        s=1'b1;
        d=1'b0;
        #40; //17
        s=1'b0;
        d=1'b0;
        #40; //18
        s=1'b0;
        d=1'b1;
        #40; //19
        s=1'b0;
        d=1'b0;
        #40; //20
        s=1'b1;
        d=1'b0;
    end
    
endmodule
