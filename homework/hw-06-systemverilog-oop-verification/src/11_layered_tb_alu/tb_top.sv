// Example 11 Top Module
`timescale 1ns/1ns
module tb_top;
  import alu_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;

  alu_if vif (clk);
  alu dut (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .valid_in (vif.valid_in),
    .op       (vif.op),
    .a        (vif.a),
    .b        (vif.b),
    .valid_out(vif.valid_out),
    .result   (vif.result)
  );

  environment env;

  initial begin
    int n = 300;
    void'($value$plusargs("NUM=%d", n));
    $display("=== Example 11: Layered ALU Testbench (NUM=%0d) ===", n);
    env = new(vif, n);
    env.run();
    $finish;
  end
endmodule
