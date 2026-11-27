`timescale 1ns/1ps
// DSD Homework 4 - Bonus testbench (Student: Chu Nguyen Phuoc Loc)
// 8 numbers LSB first; expected (256 - n) mod 256; z sampled 1 ns after x changes.
module tb;
  reg  clk = 1'b0, rst, x;
  wire z_str, z_df, z_beh;
  reg  [7:0] n, o_str, o_df, o_beh, e;
  reg  [7:0] nums [0:7];
  integer k, i, errors = 0;

  tc_str u1 (clk, rst, x, z_str);
  tc_df  u2 (clk, rst, x, z_df);
  tc_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;                          // 100 MHz

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("HW4 Bonus -");
    nums[0] = 8'h01; nums[1] = 8'h05; nums[2] = 8'h14; nums[3] = 8'h80;
    nums[4] = 8'h00; nums[5] = 8'hFF; nums[6] = 8'h6C; nums[7] = 8'h37;
    rst = 0; x = 0;
    for (k = 0; k < 8; k = k + 1) begin
      n = nums[k];
      @(negedge clk);
      rst = 1; x = 0;                            // pulse rst before each number
      #1 rst = 0;
      for (i = 0; i < 8; i = i + 1) begin
        x = n[i];                                // LSB first
        #1;                                      // sample 1 ns after x changed
        o_str[i] = z_str; o_df[i] = z_df; o_beh[i] = z_beh;
        @(negedge clk);
      end
      e = 8'd0 - n;                              // (256 - n) mod 256
      if (o_str === e && o_df === e && o_beh === e)
        $display("n=%h  -n expected=%h  str=%h df=%h beh=%h  PASS", n, e, o_str, o_df, o_beh);
      else begin
        $display("n=%h  -n expected=%h  str=%h df=%h beh=%h  FAIL", n, e, o_str, o_df, o_beh);
        errors = errors + 1;
      end
    end
    $display("checked 8 numbers");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
