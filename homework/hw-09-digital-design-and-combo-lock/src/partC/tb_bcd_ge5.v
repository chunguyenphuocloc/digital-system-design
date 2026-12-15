`timescale 1ns/1ps
module tb_bcd_ge5;
    reg  [3:0] d;
    wire       y;
    integer i, errors;

    bcd_ge5 dut (.d(d), .y(y));

    initial begin
        errors = 0;
        for (i = 0; i < 10; i = i + 1) begin
            d = i[3:0];
            #10;
            if (y !== (i >= 5)) begin
                $display("FAIL d=%0d: got y=%b expected %b", i, y, (i >= 5));
                errors = errors + 1;
            end else begin
                $display("ok   d=%0d (%b) -> y=%b", i, d, y);
            end
        end
        if (errors == 0) $display("PASS tb_bcd_ge5 (10/10 BCD digits verified)");
        else             $display("FAIL tb_bcd_ge5 (%0d errors)", errors);
        $finish;
    end
endmodule
