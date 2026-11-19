`timescale 1ns/1ps
// Phase-duration probe: 1 qsec = 16 clk = 160 ns here.
module tb_timing;

    reg  clkin = 0, btnC = 0, btnL = 0, btnR = 0, btnD = 0, btnU = 0;
    reg  [15:0] sw = 0;
    wire [15:0] led;
    wire [3:0]  an;
    wire [6:0]  seg;
    wire        dp;

    top dut (.clkin(clkin), .sw(sw), .btnU(btnU), .btnC(btnC),
             .btnL(btnL), .btnR(btnR), .btnD(btnD),
             .an(an), .seg(seg), .led(led), .dp(dp));

    always #5 clkin = ~clkin;

    reg [6:0] last = 0;
    reg [63:0] t_idle, t_showt, t_blank, t_showr, t_flash, t_update, t_done;

    always @(posedge clkin) begin
        if (dut.state !== last) begin
            $display("%8t ns  state=%b  count=%0d  scores %0d:%0d", $time, dut.state, dut.count, dut.scoreL, dut.scoreR);
            if (dut.state[5]) t_showt = $time;
            if (dut.state[4]) t_blank = $time;
            if (dut.state[3]) t_showr = $time;
            if (dut.state[2]) t_flash = $time;
            if (dut.state[1]) t_update = $time;
            if (dut.state[6]) t_done = $time;
            last = dut.state;
        end
    end

    task press_go;
        begin
            @(negedge clkin); btnC = 1;
            @(negedge clkin); @(negedge clkin);
            btnC = 0;
        end
    endtask

    initial begin
        repeat (50) @(negedge clkin);
        $display("power-on: state=%b scores %0d:%0d", dut.state, dut.scoreL, dut.scoreR);

        // ---- round 1: press left early in the window ----
        @(negedge clkin);
        sw[8] = 1'b1; sw[15] = 1'b1;
        t_idle = $time;
        press_go;
        wait (dut.state[3]);
        repeat (30) @(negedge clkin);
        @(negedge clkin); btnL = 1;
        @(negedge clkin); @(negedge clkin);
        btnL = 0;

        wait (dut.state[2]);
        wait (dut.state[6]);
        repeat (20) @(negedge clkin);

        $display("phase durations (ns): showT=%0d blank=%0d showR=%0d flash=%0d",
                 t_blank - t_showt, t_showr - t_blank, t_flash - t_showr, t_update - t_flash);
        $display("2 s should be 1280 ns, 4 s should be 2560 ns");

        // ---- round 2: no answer, must not flash ----
        @(negedge clkin);
        sw[15] = 0; sw[0] = 0;
        press_go;
        wait (dut.state[3]);
        t_showr = $time;
        wait (dut.state[6] || dut.state[2]);
        if (dut.state[2]) begin
            $display("FAIL: flash started with nobody answering");
        end else begin
            $display("no-answer round: returned to idle after %0d ns (2 s = 1280 ns)", $time - t_showr);
        end
        $finish;
    end
endmodule
