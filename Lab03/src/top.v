module top(
input clkin, 
input btnU,
input btnD,
input btnR,
input btnC,
input btnL,
input [15:0] sw,
output [15:0] led,
output [3:0] an,
output [6:0] seg,
output dp
);



// internal wires
    wire clk;
    wire [1:0] upLogic;
    wire [3:0] selectorSel;
    wire [15:0] counterQ;
    wire [3:0] hexValue;
    wire upValid;
    wire inFilter;
    wire digsel;
    wire inFilter;

// tying clk to 100MHz clock
    labCnt_clks slowit (.clkin(clkin), .greset(btnR), .clk(clk), .digsel(digsel));

// inputs
    edgeDetector DedgeDetector(.clk(clk), .button(btnD), .edge_o(dw));
    edgeDetector UedgeDetector(.clk(clk), .button(btnU), .edge_o(upLogic[0]));
    
    
//button C logic
        // FDRE #(.INIT(1'b0)) FF_0 (.C(clk), .CE(~((&counterQ[15:8]) & (~(|counterQ[5:0])))), .R(((&counterQ[15:8]) & (|counterQ[5:0]))), .D(btnC), .Q(upLogic[1]));
           // assign upValid = |upLogic;
            //This did not work, was a clock ahead, ended on ff02. and didnt work again after ff21     
                   
    //pure bit filter to see if Q is in range of FF01 to FF21
    assign in_forbidden = (&counterQ[15:8]) & 
        (|counterQ[7:0]) & 
        (~counterQ[7]) & 
        (~counterQ[6]) & 
        (~counterQ[5] | (~counterQ[4] & ~counterQ[3] & ~counterQ[2] & ~counterQ[1]));
        
    FDRE #(.INIT(1'b0)) FF_0 (.C(clk),  .CE(1'b1),  .R(in_forbidden), .D(btnC), .Q(upLogic[1]));
    assign upValid = upLogic[0] | (upLogic[1] & ~in_forbidden);


// Display stuff
    ringCounter RC (.clk(clk), .reset(1'b0), .advance(digsel), .Ring(selectorSel));
    selector SEL (.Sel(selectorSel), .N(counterQ), .H(hexValue));
    hex7seg DISP (.N(hexValue), .Seg(seg));
    assign an = ~selectorSel;
    assign dp = 1'b1;
    assign led[14:1] = {14{1'b0}};

// Main block, counter
    countUD16L mainCounter(
    .clk(clk),
    .reset(1'b0),
    .up(upValid),
    .dw(dw),
    .ld(btnL),
    .Din(sw),
    .Q(counterQ),
    .utc(led[15]),
    .dtc(led[0]));
    

endmodule