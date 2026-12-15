`timescale 1ns/1ps
module tb_mod60_cnt;
    reg        clk, reset, en;
    wire [5:0] q;
    wire       carry;
    integer cyc, exp_q, errors;

    mod60_cnt dut (.clk(clk), .reset(reset), .en(en), .q(q), .carry(carry));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_mod60_cnt.vcd");
        $dumpvars(0, tb_mod60_cnt);
        clk = 0; reset = 1; en = 0; exp_q = 0; errors = 0;
        #12 reset = 0; en = 1;

        // Verify 2 full periods (130 cycles) including a mid-count stall
        for (cyc = 0; cyc < 130; cyc = cyc + 1) begin
            if (cyc == 65) en = 0;
            else           en = 1;
            #1;
            if (q !== exp_q[5:0] || carry !== ((exp_q == 59) && en)) begin
                $display("FAIL cyc=%0d: q=%0d(exp %0d) carry=%b", cyc, q, exp_q, carry);
                errors = errors + 1;
            end
            @(posedge clk);
            if (en) exp_q = (exp_q == 59) ? 0 : exp_q + 1;
            #1;
        end
        if (errors == 0) $display("PASS tb_mod60_cnt (130 cycles, >2 full periods + stall verified)");
        else             $display("FAIL tb_mod60_cnt (%0d errors)", errors);
        $finish;
    end
endmodule
