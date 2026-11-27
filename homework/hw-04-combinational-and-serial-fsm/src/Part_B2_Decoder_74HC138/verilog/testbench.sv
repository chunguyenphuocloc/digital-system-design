`timescale 1ns/1ps
// DSD Homework 4 - B2 testbench (Student: Chu Nguyen Phuoc Loc)
// All 64 combinations of (g1, g2a_n, g2b_n, a); expected built bit by bit.
module tb;
  reg  [2:0] a;
  reg        g1, g2a_n, g2b_n;
  wire [7:0] y_str, y_df, y_beh;
  reg  [7:0] e;
  reg        en_exp;
  integer n, k, errors = 0;

  dec138_str u1 (a, g1, g2a_n, g2b_n, y_str);
  dec138_df  u2 (a, g1, g2a_n, g2b_n, y_df);
  dec138_beh u3 (a, g1, g2a_n, g2b_n, y_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B2 -");
    $display("g1 g2a_n g2b_n  a  | y_n[7:0]   result");
    for (n = 0; n < 64; n = n + 1) begin
      {g1, g2a_n, g2b_n, a} = n[5:0];
      #10;
      en_exp = (g1 == 1'b1) && (g2a_n == 1'b0) && (g2b_n == 1'b0);
      for (k = 0; k < 8; k = k + 1)
        e[k] = ~(en_exp && (k == a));          // active-LOW output k
      if (y_str === e && y_df === e && y_beh === e) begin
        if (en_exp || a == 3'd0)               // enabled rows + one row per disabled group
          $display(" %b    %b     %b    %0d  | %b  PASS", g1, g2a_n, g2b_n, a, y_str);
      end else begin
        $display(" %b    %b     %b    %0d  | s=%b d=%b b=%b exp=%b FAIL",
                 g1, g2a_n, g2b_n, a, y_str, y_df, y_beh, e);
        errors = errors + 1;
      end
    end
    $display("checked 64 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
