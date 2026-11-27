`timescale 1ns/1ps
// Self-checking testbench for det_1_00p_1:
// 1. Traces 1001000110100001 (clocks 0..15)
// 2. Compares against a reference model that counts 0s since the last 1 over 2000 random bits
module tb_regex;
  reg  clk, reset, din;
  wire z;

  det_1_00p_1 dut (.clk(clk), .reset(reset), .din(din), .z(z));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [0:15] trace_in = 16'b1_0_0_1_0_0_0_1_1_0_1_0_0_0_0_1;
  reg        seen_one;
  integer    zero_cnt, i, errors, seed, matches;
  reg        exp_z;

  task step_bit(input b, input integer clk_idx, input verbose);
    begin
      din = b;
      #1;
      exp_z = seen_one && (zero_cnt >= 2) && (b == 1'b1);
      if (verbose)
        $display(" %2d |  %b  |   %0d   |  %b  (exp=%b) | seen_one=%b zero_cnt=%0d",
                 clk_idx, b, dut.state, z, exp_z, seen_one, zero_cnt);
      if (z !== exp_z) begin
        $display("ERROR clk %0d: got z=%b, exp %b", clk_idx, z, exp_z);
        errors = errors + 1;
      end
      if (exp_z) matches = matches + 1;
      @(posedge clk); #1;
      if (b == 1'b1) begin
        seen_one = 1'b1;
        zero_cnt = 0;
      end else if (seen_one) begin
        zero_cnt = zero_cnt + 1;
      end
    end
  endtask

  initial begin
    errors = 0; seed = 404; matches = 0;
    reset = 1; din = 0; seen_one = 0; zero_cnt = 0;
    @(posedge clk); #1;
    reset = 0;

    $display("clk | din | state |  z          | ref model state");
    $display("----+-----+-------+-------------+----------------");
    for (i = 0; i < 16; i = i + 1)
      step_bit(trace_in[i], i, 1);

    for (i = 0; i < 2000; i = i + 1)
      step_bit($random(seed) & 1, i + 16, 0);

    if (errors == 0)
      $display("P04 tb_regex: 16-bit trace (z=1 at clks 3,7,15) + 2000 random bits (%0d matches) verified, 0 errors -> *** PASS ***", matches);
    else
      $display("P04 tb_regex: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
