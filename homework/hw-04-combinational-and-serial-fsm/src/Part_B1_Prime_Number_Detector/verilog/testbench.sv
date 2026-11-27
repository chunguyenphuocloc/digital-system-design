`timescale 1ns/1ps
// DSD Homework 4 - B1 testbench (Student: Chu Nguyen Phuoc Loc)
// All 16 inputs; expected p by trial division (NOT from the equation).
module tb;
  reg  [3:0] n;
  wire p_str, p_df, p_beh;
  reg  p_exp;
  integer i, d, errors = 0;

  prime4_str u1 (n, p_str);
  prime4_df  u2 (n, p_df);
  prime4_beh u3 (n, p_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B1 -");
    $display(" n  n3n2n1n0 | p(s d b) exp");
    for (i = 0; i < 16; i = i + 1) begin
      n = i;
      #10;
      // trial division: prime iff n >= 2 and no divisor d in 2..n-1
      p_exp = (i >= 2);
      for (d = 2; d < i; d = d + 1)
        if ((i % d) == 0) p_exp = 1'b0;
      if (p_str === p_exp && p_df === p_exp && p_beh === p_exp)
        $display("%2d    %b    |    %b%b%b    %b  PASS", i, n, p_str, p_df, p_beh, p_exp);
      else begin
        $display("%2d    %b    |    %b%b%b    %b  FAIL", i, n, p_str, p_df, p_beh, p_exp);
        errors = errors + 1;
      end
    end
    $display("checked 16 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
