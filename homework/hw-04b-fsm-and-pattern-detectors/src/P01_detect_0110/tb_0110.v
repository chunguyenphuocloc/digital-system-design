`timescale 1ns/1ps
// Self-checking testbench for P01:
// 1. Verifies Table 4 timing trace: 0 1 1 0 1 1 0 0 1 1 0 1 0 (clocks 0..12)
// 2. Compares both Moore and Mealy against a 4-bit shift-register reference over 2000 random bits
module tb_0110;
  reg  clk, reset, din;
  wire z_moore, z_mealy;

  det0110_moore u_moore (.clk(clk), .reset(reset), .din(din), .z(z_moore));
  det0110_mealy u_mealy (.clk(clk), .reset(reset), .din(din), .z(z_mealy));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [0:12] seq = 13'b0_1_1_0_1_1_0_0_1_1_0_1_0;
  reg [2:0]  hist;
  integer    cnt_bits, i, errors, seed, matches;
  reg        exp_mealy, exp_moore_pre, exp_moore_post;

  initial begin
    errors = 0; seed = 2026;
    reset = 1; din = 0; hist = 3'b000; cnt_bits = 0; exp_moore_pre = 0; matches = 0;
    @(posedge clk); #1;
    reset = 0;

    $display("clk | din | Mealy_z | Moore_z(pre-edge) | Moore_z(post-edge)");
    $display("----+-----+---------+-------------------+-------------------");
    for (i = 0; i < 13; i = i + 1) begin
      din = seq[i];
      #1; // sample Mealy and pre-edge Moore during cycle i
      exp_mealy = (cnt_bits >= 3) && ({hist, din} == 4'b0110);
      if (z_mealy !== exp_mealy || z_moore !== exp_moore_pre) begin
        $display("ERROR pre clk %0d: mealy=%b(exp %b) moore_pre=%b(exp %b)",
                 i, z_mealy, exp_mealy, z_moore, exp_moore_pre);
        errors = errors + 1;
      end
      @(posedge clk); #1; // sample post-edge Moore after posedge of cycle i
      exp_moore_post = exp_mealy;
      $display(" %2d |  %b  |    %b    |         %b         |         %b",
               i, din, exp_mealy, exp_moore_pre, z_moore);
      if (z_moore !== exp_moore_post) begin
        $display("ERROR post clk %0d: moore_post=%b(exp %b)", i, z_moore, exp_moore_post);
        errors = errors + 1;
      end
      hist = {hist[1:0], din};
      cnt_bits = cnt_bits + 1;
      exp_moore_pre = exp_moore_post;
    end

    // 2000 random bits
    for (i = 0; i < 2000; i = i + 1) begin
      din = $random(seed) & 1;
      #1;
      exp_mealy = (cnt_bits >= 3) && ({hist, din} == 4'b0110);
      if (exp_mealy) matches = matches + 1;
      if (z_mealy !== exp_mealy || z_moore !== exp_moore_pre) errors = errors + 1;
      @(posedge clk); #1;
      if (z_moore !== exp_mealy) errors = errors + 1;
      hist = {hist[1:0], din};
      cnt_bits = cnt_bits + 1;
      exp_moore_pre = exp_mealy;
    end

    if (errors == 0)
      $display("P01 tb_0110: Table 4 trace + 2000 random bits (%0d matches) verified, 0 errors -> *** PASS ***", matches);
    else
      $display("P01 tb_0110: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
