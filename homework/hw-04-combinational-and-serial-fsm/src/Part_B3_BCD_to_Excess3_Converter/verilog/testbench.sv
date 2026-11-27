`timescale 1ns/1ps
// DSD Homework 4 - B3 testbench (Student: Chu Nguyen Phuoc Loc)
// Check only the 10 valid digits; print outputs for 10..15 as don't care.
module tb;
  reg  [3:0] b;
  wire [3:0] x_str, x_df, x_beh;
  reg  [3:0] e;
  integer i, errors = 0;

  bcd2xs3_str u1 (b, x_str);
  bcd2xs3_df  u2 (b, x_df);
  bcd2xs3_beh u3 (b, x_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B3 -");
    $display(" b   b3b2b1b0 | x(str df beh)        result");
    for (i = 0; i < 16; i = i + 1) begin
      b = i;
      #10;
      if (i <= 9) begin
        e = i + 3;                       // Excess-3 = digit + 3
        if (x_str === e && x_df === e && x_beh === e)
          $display("%2d    %b   |  %b %b %b    exp %b  PASS", i, b, x_str, x_df, x_beh, e);
        else begin
          $display("%2d    %b   |  %b %b %b    exp %b  FAIL", i, b, x_str, x_df, x_beh, e);
          errors = errors + 1;
        end
      end else
        $display("%2d    %b   |  %b %b %b    don't care (not checked)", i, b, x_str, x_df, x_beh);
    end
    $display("checked 10 valid BCD digits");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
