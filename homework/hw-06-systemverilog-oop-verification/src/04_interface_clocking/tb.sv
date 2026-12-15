// Example 04 TB: Interface & Clocking Block Verification
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ps
module tb;
  logic clk = 0;
  always #5 clk = ~clk;

  add_if vif (clk);
  adder_reg dut (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .in_valid (vif.in_valid),
    .a        (vif.a),
    .b        (vif.b),
    .sum      (vif.sum),
    .out_valid(vif.out_valid)
  );

  int errs = 0;
  logic [7:0] va, vb;
  logic [8:0] exp;

  initial begin
    $timeformat(-9, 0, " ns", 0);
    $display("=== Example 04: Interface & Clocking Block (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    vif.rst_n = 0;
    vif.cb.in_valid <= 0;
    vif.cb.a <= 0;
    vif.cb.b <= 0;
    @(vif.cb);             // t = 5 ns
    vif.rst_n = 1;
    @(vif.cb);             // t = 15 ns

    for (int k = 0; k < 5; k++) begin
      va  = 8'(50 * k);
      vb  = 8'(20 * k + 7);
      exp = {1'b0, va} + {1'b0, vb};

      vif.cb.a        <= va;
      vif.cb.b        <= vb;
      vif.cb.in_valid <= 1'b1;
      @(vif.cb);           // DUT captures at next edge (t = 25, 45, ...)
      vif.cb.in_valid <= 1'b0;
      @(vif.cb);           // Sample result at t = 35, 55, 75, 95, 115 ns

      if (vif.cb.out_valid !== 1'b1 || vif.cb.sum !== exp) begin
        errs++;
        $display("t=%t | k=%0d a=%3d b=%3d | MISMATCH out_valid=%b sum=%3d (exp=%3d)",
                 $realtime, k, va, vb, vif.cb.out_valid, vif.cb.sum, exp);
      end else begin
        $display("t=%t | k=%0d a=%3d b=%3d | sum=%3d out_valid=%b OK",
                 $realtime, k, va, vb, vif.cb.sum, vif.cb.out_valid);
      end
    end

    $display("RESULT: errs = %0d -> %s", errs, (errs == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
