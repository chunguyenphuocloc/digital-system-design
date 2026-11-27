`timescale 1ns/1ps
// DSD Homework 4 - B4 testbench (Student: Chu Nguyen Phuoc Loc)
// 10 x 10 x 2 = 200 valid inputs; expected with / and % on integers.
module tb;
  reg  [3:0] a, b;
  reg        cin;
  wire [3:0] s_str, s_df, s_beh;
  wire       co_str, co_df, co_beh;
  integer ia, ib, ic, t, e_s, e_c, errors = 0, count = 0;

  bcdadd_str u1 (a, b, cin, s_str, co_str);
  bcdadd_df  u2 (a, b, cin, s_df,  co_df);
  bcdadd_beh u3 (a, b, cin, s_beh, co_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 B4 -");
    $display(" a b cin | cout s (str df beh) | expected");
    for (ia = 0; ia <= 9; ia = ia + 1)
      for (ib = 0; ib <= 9; ib = ib + 1)
        for (ic = 0; ic <= 1; ic = ic + 1) begin
          a = ia; b = ib; cin = ic;
          #10;
          t   = ia + ib + ic;
          e_c = t / 10;
          e_s = t % 10;
          count = count + 1;
          if (co_str === e_c[0] && co_df === e_c[0] && co_beh === e_c[0] &&
              s_str === e_s[3:0] && s_df === e_s[3:0] && s_beh === e_s[3:0]) begin
            if (ia == ib)                       // sample: a = b
              $display(" %0d %0d  %b  | %b %b %b %b | %0d%0d  PASS", ia, ib, cin,
                       co_str, s_str, s_df, s_beh, e_c, e_s);
          end else begin
            $display(" %0d %0d  %b  | s=%b%b d=%b%b b=%b%b | %0d%0d  FAIL", ia, ib, cin,
                     co_str, s_str, co_df, s_df, co_beh, s_beh, e_c, e_s);
            errors = errors + 1;
          end
        end
    $display("checked %0d input combinations", count);
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
