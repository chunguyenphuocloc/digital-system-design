`timescale 1ns/1ps
// Self-checking testbench comparing eq_mealy and eq_moore
// Input stream: 0 0 1 1 1 0 0 1 0 1 1 0 + 500 random bits
module tb_eq;
  reg  clk, reset, din;
  wire z_mealy, z_moore;

  eq_mealy u_mealy (.clk(clk), .reset(reset), .din(din), .z(z_mealy));
  eq_moore u_moore (.clk(clk), .reset(reset), .din(din), .z(z_moore));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [0:11] seq = 12'b0_0_1_1_1_0_0_1_0_1_1_0;
  reg prev_bit, has_prev, exp_mealy, exp_moore;
  integer i, errors, seed;

  initial begin
    errors = 0; seed = 77;
    reset = 1; din = 0; has_prev = 0; prev_bit = 0; exp_moore = 0;
    @(posedge clk); #1;
    reset = 0;

    $display("clk | din | Mealy_z (same clk) | Moore_z (after posedge)");
    $display("----+-----+--------------------+------------------------");
    for (i = 0; i < 12; i = i + 1) begin
      din = seq[i];
      #1; // Mealy settles before clock edge
      exp_mealy = has_prev ? (din == prev_bit) : 1'b0;
      if (z_mealy !== exp_mealy) begin
        $display("ERROR Mealy clk %0d: got %b exp %b", i, z_mealy, exp_mealy);
        errors = errors + 1;
      end
      @(posedge clk); #1; // Moore updates after clock edge to match exp_mealy
      exp_moore = exp_mealy;
      $display(" %2d |  %b  |         %b          |           %b",
               i, din, exp_mealy, z_moore);
      if (z_moore !== exp_moore) begin
        $display("ERROR Moore clk %0d: got %b exp %b", i, z_moore, exp_moore);
        errors = errors + 1;
      end
      prev_bit = din;
      has_prev = 1'b1;
    end

    // 500 random bits
    for (i = 0; i < 500; i = i + 1) begin
      din = $random(seed) & 1;
      #1;
      exp_mealy = has_prev ? (din == prev_bit) : 1'b0;
      if (z_mealy !== exp_mealy) errors = errors + 1;
      @(posedge clk); #1;
      if (z_moore !== exp_mealy) errors = errors + 1;
      prev_bit = din;
      has_prev = 1'b1;
    end

    if (errors == 0)
      $display("F04 tb_eq: 512 cycles checked (Mealy & Moore match 100%%), 0 errors -> *** PASS ***");
    else
      $display("F04 tb_eq: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
