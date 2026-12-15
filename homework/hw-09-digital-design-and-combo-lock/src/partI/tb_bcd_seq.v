`timescale 1ns/1ps
module tb_bcd_seq;
    reg        clk, reset, en;
    wire [3:0] q_bug, q_ok;
    integer i, exp_q, err_weak, err_strong_bug, err_strong_ok;

    bcd_cnt_buggy #(1) u_bug (.clk(clk), .reset(reset), .en(en), .q(q_bug));
    bcd_cnt_buggy #(0) u_ok  (.clk(clk), .reset(reset), .en(en), .q(q_ok));

    always #5 clk = ~clk;

    initial begin
        clk = 0; reset = 1; en = 1; err_weak = 0; err_strong_bug = 0; err_strong_ok = 0;
        #12 reset = 0;

        // Weak TB (only 8 cycles: 0..7 -> MISSES the bug at 9->10!)
        for (i = 0; i < 8; i = i + 1) begin
            #1;
            if (q_bug !== i[3:0]) err_weak = err_weak + 1;
            @(posedge clk);
        end
        $display("Weak TB (8 cycles) on BUGGY BCD counter: %0d errors (BUG MISSED!)", err_weak);

        // Improved TB (reset + 25 cycles checking every state mod 10 & wrap-around 9->0)
        #2; reset = 1; #10; reset = 0;
        exp_q = 0;
        for (i = 0; i < 25; i = i + 1) begin
            #1;
            if (q_bug !== exp_q[3:0]) err_strong_bug = err_strong_bug + 1;
            if (q_ok  !== exp_q[3:0]) err_strong_ok  = err_strong_ok  + 1;
            @(posedge clk);
            exp_q = (exp_q == 9) ? 0 : exp_q + 1;
        end
        $display("Improved TB (25 cycles) on BUGGY BCD counter: %0d errors (BUG CAUGHT!)", err_strong_bug);
        $display("Improved TB (25 cycles) on FIXED BCD counter: %0d errors", err_strong_ok);
        if (err_weak == 0 && err_strong_bug > 0 && err_strong_ok == 0)
            $display("PASS tb_bcd_seq (demonstrated weak miss + improved catch)");
        else
            $display("FAIL tb_bcd_seq");
        $finish;
    end
endmodule
