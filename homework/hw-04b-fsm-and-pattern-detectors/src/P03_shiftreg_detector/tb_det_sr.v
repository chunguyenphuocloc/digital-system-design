`timescale 1ns/1ps
// Self-checking testbench for det_sr:
// Compares det_sr (pattern=0110) with det0110_mealy over 3000 random bits,
// and also counts matches for 1001 and 1111 simultaneously.
module tb_det_sr;
  reg  clk, reset, din;
  wire z_fsm_0110, z_sr_0110, z_sr_1001, z_sr_1111;

  det0110_mealy     u_fsm  (.clk(clk), .reset(reset), .din(din), .z(z_fsm_0110));
  det_sr #(.N(4))   u_0110 (.clk(clk), .reset(reset), .din(din), .pattern(4'b0110), .z(z_sr_0110));
  det_sr #(.N(4))   u_1001 (.clk(clk), .reset(reset), .din(din), .pattern(4'b1001), .z(z_sr_1001));
  det_sr #(.N(4))   u_1111 (.clk(clk), .reset(reset), .din(din), .pattern(4'b1111), .z(z_sr_1111));

  initial clk = 0;
  always #5 clk = ~clk;

  integer i, errors, seed;
  integer c_0110, c_1001, c_1111;

  initial begin
    errors = 0; seed = 3000;
    c_0110 = 0; c_1001 = 0; c_1111 = 0;
    reset = 1; din = 0;
    @(posedge clk); #1;
    reset = 0;

    for (i = 0; i < 3000; i = i + 1) begin
      din = $random(seed) & 1;
      #1;
      if (z_sr_0110 !== z_fsm_0110) begin
        $display("ERROR bit %0d: det_sr=%b != det0110_mealy=%b", i, z_sr_0110, z_fsm_0110);
        errors = errors + 1;
      end
      if (z_sr_0110) c_0110 = c_0110 + 1;
      if (z_sr_1001) c_1001 = c_1001 + 1;
      if (z_sr_1111) c_1111 = c_1111 + 1;
      @(posedge clk); #1;
    end

    $display("  3000 random bits compared (det_sr vs det0110_mealy): %0d differences", errors);
    $display("  Match counts over 3000 random bits (expected ~3000/16 = 187.5):");
    $display("    pattern 0110 : %0d matches", c_0110);
    $display("    pattern 1001 : %0d matches", c_1001);
    $display("    pattern 1111 : %0d matches", c_1111);

    if (errors == 0)
      $display("P03 tb_det_sr: 3000 random bits verified with 0 differences -> *** PASS ***");
    else
      $display("P03 tb_det_sr: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
