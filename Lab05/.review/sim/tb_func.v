`timescale 1ns/1ps
// Functional conformance testbench (review harness, not the student's).
module tb_func;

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

    integer errors = 0;
    integer expL = 3, expR = 3;

    task wait_state(input integer idx);
        integer n;
        begin
            n = 0;
            while (!dut.state[idx] && n < 200000) begin
                @(posedge clkin); #1; n = n + 1;
            end
            if (n >= 200000) begin
                $display("FATAL: timeout waiting for state bit %0d at %0t", idx, $time);
                $finish;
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

    function integer pc6(input [5:0] v);
        integer k;
        begin
            pc6 = 0;
            for (k = 0; k < 6; k = k + 1) pc6 = pc6 + v[k];
        end
    endfunction

    // lmode/rmode: 0 = no press, 1 = press with Higher, 2 = press with Lower
    task do_round(input integer cheat, input integer lmode, input integer rmode);
        reg [5:0] T, R;
        integer gl, gr, cl, cr, n;
        begin
            wait_state(6);

            @(negedge clkin);
            sw = 16'b0;
            sw[15] = (lmode == 1);
            sw[0]  = (rmode == 1);
            if (cheat == 0) sw[8] = 1'b1;
            if (cheat == 1) sw[6] = 1'b1;
            if (cheat == 2) sw[7] = 1'b1;

            press_go;
            wait_state(3);              // show_r, T and R are loaded now

            T = dut.T_val;
            R = dut.R_val;

            cl = (lmode != 0) && (((lmode == 1) && (R > T)) || ((lmode == 2) && (R < T)));
            cr = (rmode != 0) && (((rmode == 1) && (R > T)) || ((rmode == 2) && (R < T)));

            // reference model of the scoring rules
            gl = 0; gr = 0;
            if (lmode != 0) begin
                if (!cl) gl = -1;
                else if (!(rmode != 0 && cr)) gl = +1;
            end
            if (rmode != 0) begin
                if (!cr) gr = -1;
                else if (!(lmode != 0 && cl)) gr = +1;
            end

            repeat (30) @(negedge clkin);

            if (lmode != 0) begin
                @(negedge clkin); btnL = 1;
                @(negedge clkin); @(negedge clkin);
                btnL = 0;
            end
            if (rmode != 0) begin
                @(negedge clkin); btnR = 1;
                @(negedge clkin); @(negedge clkin);
                btnR = 0;
            end

            // wait for the round to finish (flash if anyone pressed, idle otherwise)
            n = 0;
            while (!(dut.state[2] || dut.state[6] || dut.state[0]) && n < 200000) begin
                @(posedge clkin); #1; n = n + 1;
            end
            n = 0;
            while (!(dut.state[6] || dut.state[0]) && n < 200000) begin
                @(posedge clkin); #1; n = n + 1;
            end
            repeat (5) @(negedge clkin);

            expL = expL + gl;
            expR = expR + gr;

            if (dut.scoreL !== {6{1'b0}} + ((1 << expL) - 1)) begin
                $display("FAIL scoreL: got %b (%0d) expected %0d  [T=%0d R=%0d l=%0d r=%0d]",
                         dut.scoreL, pc6(dut.scoreL), expL, T, R, lmode, rmode);
                errors = errors + 1;
            end
            if (dut.scoreR !== {6{1'b0}} + ((1 << expR) - 1)) begin
                $display("FAIL scoreR: got %b (%0d) expected %0d  [T=%0d R=%0d l=%0d r=%0d]",
                         dut.scoreR, pc6(dut.scoreR), expR, T, R, lmode, rmode);
                errors = errors + 1;
            end

            $display("round T=%2d R=%2d L=%d/%0d R=%d/%0d  scores %0d:%0d  state=%b",
                     T, R, lmode, cl, rmode, cr, pc6(dut.scoreL), pc6(dut.scoreR), dut.state);

            // game-over bookkeeping
            if ((expL == 6) || (expR == 6) || ((expL == 0) && (expR != 0)) || ((expR == 0) && (expL != 0))) begin
                if (!dut.state[0]) begin
                    $display("FAIL: expected game over, state=%b", dut.state);
                    errors = errors + 1;
                end
            end else if (dut.state[0]) begin
                $display("FAIL: game over asserted early, scores %0d:%0d", expL, expR);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // let the design settle
        repeat (50) @(negedge clkin);

        if (dut.scoreL !== 6'b000111 || dut.scoreR !== 6'b000111) begin
            $display("FAIL: power-on score %b %b (expected 000111 000111)", dut.scoreL, dut.scoreR);
            errors = errors + 1;
        end
        if (dut.state !== 7'b1000000) begin
            $display("FAIL: power-on state %b (expected idle)", dut.state);
            errors = errors + 1;
        end

        // 1) left correct alone
        do_round(0, 1, 0);
        // 2) both correct: no score change
        do_round(0, 1, 1);
        // 3) both wrong: both lose one
        do_round(0, 2, 2);
        // 4) left correct, right wrong
        do_round(0, 1, 2);
        // 5) right correct alone
        do_round(0, 0, 1);
        // 6) nobody answers
        do_round(0, 0, 0);
        // 7) tie, left presses (must lose a point)
        do_round(1, 1, 0);
        // 8-10) left correct alone until 6 points -> game over
        do_round(0, 1, 0);
        do_round(0, 1, 0);
        do_round(0, 1, 0);

        if (!dut.state[0]) begin
            $display("FAIL: game did not end at 6 points");
            errors = errors + 1;
        end
        repeat (10) @(negedge clkin);
        if (an !== 4'b0000 || seg !== 7'b1111111 || dp !== 1'b0) begin
            $display("FAIL game-over display: an=%b seg=%b dp=%b", an, seg, dp);
            errors = errors + 1;
        end else begin
            $display("game-over display OK (an=0000 seg=1111111 dp=0)");
        end

        $display("---------------------------------------------");
        $display("functional result: %0d error(s)", errors);
        $display("---------------------------------------------");
        $finish;
    end
endmodule
