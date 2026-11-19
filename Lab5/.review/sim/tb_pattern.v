`timescale 1ns/1ps
// Pattern / display timing probe (review harness).
module tb_pattern;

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

    integer i;

    task wait_state(input integer idx);
        integer n;
        begin
            n = 0;
            while (!dut.state[idx] && n < 200000) begin
                @(posedge clkin); #1; n = n + 1;
            end
        end
    endtask

    task press_go;
        begin
            @(negedge clkin); btnC = 1;
            @(negedge clkin); @(negedge clkin);
            btnC = 0;
        end
    endtask

    initial begin
        repeat (50) @(negedge clkin);
        $display("t=0 scores %0d:%0d state=%b an=%b dp=%b", dut.scoreL, dut.scoreR, dut.state, an, dp);

        // ---- round: left answers correctly (higher), right does nothing ----
        @(negedge clkin);
        sw[8] = 1'b1; sw[15] = 1'b1; sw[0] = 1'b0;
        press_go;
        wait_state(5);
        $display("SHOW_T : an=%b seg=%b hexval=%h  T=%0d R=%0d", an, seg, dut.hexval, dut.T_val, dut.R_val);
        wait_state(4);
        $display("BLANK  : an=%b seg=%b", an, seg);
        wait_state(3);
        $display("SHOW_R : an=%b seg=%b hexval=%h  T=%0d R=%0d", an, seg, dut.hexval, dut.T_val, dut.R_val);

        repeat (20) @(negedge clkin);
        @(negedge clkin); btnL = 1;
        @(negedge clkin); @(negedge clkin);
        btnL = 0;

        wait_state(2);
        // let the pattern start, then sample once per qsec for 17 qsec (4 s + 1)
        @(posedge dut.qsec); #1;
        $display("flash starts: ledsL=%b ledsR=%b an=%b", dut.ledsL, dut.ledsR, an);
        for (i = 0; i < 17; i = i + 1) begin
            $display("  qsec %2d  ledsL=%b (led[15:10]=%b)  ledsR=%b  ring=%b  blink=%b  flash_en=%b",
                     i, dut.ledsL, led[15:10], dut.ledsR, dut.sdL.ring, dut.sdL.blink, dut.state[2]);
            @(posedge dut.qsec); #1;
        end

        wait_state(6);
        @(negedge clkin);
        $display("after round: scores %0d:%0d  state=%b an=%b dp=%b", dut.scoreL, dut.scoreR, dut.state, an, dp);

        // ---- round: right answers wrongly (lower while R>T), loses ----
        @(negedge clkin); sw[15] = 1'b0; sw[0] = 1'b0;
        press_go;
        wait_state(3);
        repeat (20) @(negedge clkin);
        sw[0] = 1'b0;
        @(negedge clkin); btnR = 1;
        @(negedge clkin); @(negedge clkin);
        btnR = 0;
        wait_state(2);
        @(posedge dut.qsec); #1;
        $display("lose-pattern flash: ledsR=%b blink=%b", dut.ledsR, dut.sdL.blink);
        for (i = 0; i < 10; i = i + 1) begin
            $display("  qsec %2d  ledsR=%b blink=%b", i, dut.ledsR, dut.sdL.blink);
            @(posedge dut.qsec); #1;
        end

        $finish;
    end
endmodule
