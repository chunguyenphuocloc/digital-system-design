`timescale 1ns/1ps
module tb_dec2to4_tv;
    reg        en;
    reg  [1:0] a;
    reg  [3:0] y_exp;
    wire [3:0] y;
    reg  [6:0] tv [0:7];
    integer i, errors;

    dec2to4_en dut (.en(en), .a(a), .y(y));

    initial begin
        $readmemb("dec2to4_en.tv", tv);
        errors = 0;
        for (i = 0; i < 8; i = i + 1) begin
            {en, a, y_exp} = tv[i];
            #10;
            if (y !== y_exp) begin
                $display("FAIL vec %0d: en=%b a=%b got=%b exp=%b", i, en, a, y, y_exp);
                errors = errors + 1;
            end else begin
                $display("ok   vec %0d: en=%b a=%b -> y=%b", i, en, a, y);
            end
        end
        if (errors == 0) $display("PASS tb_dec2to4_tv (8/8 test vectors verified)");
        else             $display("FAIL tb_dec2to4_tv (%0d errors)", errors);
        $finish;
    end
endmodule
