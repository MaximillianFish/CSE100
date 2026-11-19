`timescale 1ns / 1ps

//test for left answers correctly and no one answers

module top_tb();

    reg  clkin, btnC, btnL, btnR, btnD, btnU; // board inputs
    reg  [15:0] sw;
    wire [15:0] led;
    wire [3:0] an;
    wire [6:0] seg;
    wire dp; //active low so its 1 the whole wave form since a game never finishes

// the whole design
    top top_testing (
        .clkin(clkin), .sw(sw),
        .btnC(btnC), .btnL(btnL), .btnR(btnR), .btnD(btnD), .btnU(btnU),
        .an(an), .seg(seg), .led(led), .dp(dp)
    );

// 1 hot bus to look at in the wave form to confirm its actually 1 hot
    wire [6:0] state = top_testing.state;

// same board clock as before, 100 MHz. Broken into slower clocks  through clk
    initial begin
        clkin = 1'b0; //clock starts at 0
        forever #5 clkin = ~clkin;
    end


// one full round. 1 qsec is 640 ns here, so 2 secs is 5120 ns
    initial begin
        // setting values to 0 to start. Will mess with their values durring testing.
        sw = 16'b0; btnU = 1'b0; btnC = 1'b0; btnL = 1'b0; btnR = 1'b0; btnD = 1'b0;

        //delay
        #1000;

// #################### LEFT PLAYER WINS ####################
// sw8 makes R = T+1, so higher high is the right answer
        sw[8] = 1'b1;
        sw[15] = 1'b1;

        btnC = 1'b1;
        #640; //IDLE transitions to SHOW_T, T loads
        btnC = 1'b0;

        #5120; //T on an[3:2] for 2 secs
        #5120; //display blank for 2 secs

        #1920; //a bit into the answer window
        btnL = 1'b1;
        #640; //left press latched, higher high so its right
        btnL = 1'b0;

        #640;
        #640; //still in SHOW_R, one answer so the window stays open
        #3200; //window times out

        #10240; //left flashes the win pattern for 4 secs

        #1280; //back in IDLE, left should have 4 points

// #################### NOBODY ANSWERS ####################
        #640;
        btnC = 1'b1;
        #640; //IDLE transitions to SHOW_T
        btnC = 1'b0;

        #5120; //T on the display
        #5120; //display blank

        #5120; //R on the display, select is never pressed
        #1920; //round is over straight away, nothing flashes

        #640;
        #640; //final time pad

        $finish;
    end
endmodule