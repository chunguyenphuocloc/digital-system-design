`timescale 1ns/1ps
module tb_gcd6;
    reg        clk, reset, start;
    reg  [5:0] a_in, b_in;
    wire [5:0] gcd_out;
    wire       done;
    integer i, j, exp_g, errors, total;

    gcd6 dut (.clk(clk), .reset(reset), .start(start), .a_in(a_in), .b_in(b_in), .gcd_out(gcd_out), .done(done));
    always #5 clk = ~clk;

    function [5:0] ref_gcd;
        input [5:0] x, y;
        reg [5:0] u, v;
        begin
            u = x; v = y;
            while (u != v) begin
                if (u > v) u = u - v;
                else       v = v - u;
            end
            ref_gcd = u;
        end
    endfunction

    initial begin
        $dumpfile("tb_gcd6.vcd");
        $dumpvars(0, tb_gcd6);
        clk = 0; reset = 1; start = 0; a_in = 0; b_in = 0;
        errors = 0; total = 0;
        #12 reset = 0;

        // Exhaustive check of ALL 63 x 63 = 3969 pairs (1..63)
        for (i = 1; i <= 63; i = i + 1) begin
            for (j = 1; j <= 63; j = j + 1) begin
                @(negedge clk);
                a_in = i[5:0]; b_in = j[5:0];
                start = 1;
                @(negedge clk);
                start = 0;
                while (!done) @(negedge clk);
                exp_g = ref_gcd(i[5:0], j[5:0]);
                if (gcd_out !== exp_g[5:0]) begin
                    $display("FAIL gcd(%0d,%0d): got %0d exp %0d", i, j, gcd_out, exp_g);
                    errors = errors + 1;
                end
                total = total + 1;
            end
        end
        if (errors == 0) $display("PASS tb_gcd6 (%0d/3969 pairs 1..63 verified)", total);
        else             $display("FAIL tb_gcd6 (%0d errors)", errors);
        $finish;
    end
endmodule
