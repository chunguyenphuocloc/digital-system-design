`timescale 1ns/1ps
module tb_cmp4_sub;
    reg  [3:0] a, b;
    wire       eq, gt, lt;
    integer i, j, errors;

    cmp4_sub dut (.a(a), .b(b), .eq(eq), .gt(gt), .lt(lt));

    initial begin
        errors = 0;
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                a = i[3:0]; b = j[3:0];
                #1;
                if (eq !== (i == j) || gt !== (i > j) || lt !== (i < j)) begin
                    $display("FAIL a=%0d b=%0d: eq=%b gt=%b lt=%b", i, j, eq, gt, lt);
                    errors = errors + 1;
                end
            end
        end
        if (errors == 0) $display("PASS tb_cmp4_sub (256/256 unsigned pairs verified)");
        else             $display("FAIL tb_cmp4_sub (%0d errors)", errors);
        $finish;
    end
endmodule
