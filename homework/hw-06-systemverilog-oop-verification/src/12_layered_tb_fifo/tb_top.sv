// Example 12 Top Module
`timescale 1ns/1ns
module tb_top;
  import fifo_pkg::*;
  logic clk = 0;
  always #5 clk = ~clk;

  fifo_if vif (clk);
  fifo dut (
    .clk  (clk),
    .rst_n(vif.rst_n),
    .wr_en(vif.wr_en),
    .rd_en(vif.rd_en),
    .din  (vif.din),
    .dout (vif.dout),
    .full (vif.full),
    .empty(vif.empty),
    .count(vif.count)
  );

  environment env;

  initial begin
    $display("=== Example 12: Layered FIFO Testbench (fill / random / drain) ===");
    env = new(vif);
    env.run();
    $finish;
  end
endmodule
