`timescale 1ns/1ps
// Self-checking testbench for odd1_even0: counts total 1s and 0s as reference model
module tb_odd1_even0;
  reg  clk, reset, din;
  wire z;
  odd1_even0 dut (.clk(clk), .reset(reset), .din(din), .z(z));

  initial clk = 0;
  always #5 clk = ~clk;

  integer cnt1, cnt0, i, errors, seed;
  reg exp_z;
  reg [0:11] dir_vec = 12'b1_0_0_1_1_0_1_0_0_0_1_1;

  task apply_bit(input b, input verbose);
    begin
      din = b;
      @(posedge clk); #1;
      if (b) cnt1 = cnt1 + 1;
      else   cnt0 = cnt0 + 1;
      exp_z = ((cnt1 % 2) == 1) && ((cnt0 % 2) == 0);
      if (verbose)
        $display("  din=%b | cnt1=%2d cnt0=%2d | state=%b z=%b (exp=%b)",
                 b, cnt1, cnt0, dut.state, z, exp_z);
      if (z !== exp_z) begin
        $display("ERROR: cnt1=%0d cnt0=%0d -> z=%b, exp=%b", cnt1, cnt0, z, exp_z);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    errors = 0; seed = 99;
    reset = 1; din = 0; cnt1 = 0; cnt0 = 0;
    @(posedge clk); #1;
    reset = 0;
    if (z !== 1'b0) errors = errors + 1;

    $display("Directed trace (12 bits covering all 8 arrows):");
    for (i = 0; i < 12; i = i + 1)
      apply_bit(dir_vec[i], 1);

    // 500 random bits
    for (i = 0; i < 500; i = i + 1)
      apply_bit($random(seed) & 1, 0);

    if (errors == 0)
      $display("F03 tb_odd1_even0: 512 bits checked, 0 errors -> *** PASS ***");
    else
      $display("F03 tb_odd1_even0: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
