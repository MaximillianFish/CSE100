module edgeDetector(
    input clk,
    input reset, // You might not use this port.
    input button,
    output edge_o // edge is a keyword, so we'll use _o here.
);

// Internal Wire
    wire prevQ;
// FF
    FDRE #(.INIT(1'b0)) FF_0 (.C(clk), .CE(1'b1), .R(reset), .D(button), .Q(prevQ));
// output logic, button is current state
    assign edge_o = button & ~prevQ;

endmodule
