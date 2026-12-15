// Part F1 - P3: After reset is released, ready rises within 10 cycles.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1, ready = 0;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P3_RDY: assert property (@(posedge clk) disable iff (rst) $fell(rst) |-> ##[1:10] $rose(ready))
            else $display("  cycle %2d: P3_RDY FAIL (ready did not rise within 10 cycles)", cyc());
  C3_RDY: cover  property (@(posedge clk) disable iff (rst) $fell(rst) ##[1:10] $rose(ready))
            $display("  cycle %2d: P3_RDY PASS (cover hit)", cyc());

  initial begin
    $display("=== F1 P3: $fell(rst) |-> ##[1:10] $rose(ready) ===");
    // Scenario 1 (PASS): ready rises 4 cycles after rst falls
    rst = 1; ready = 0; repeat (2) @(negedge clk);
    rst = 0; repeat (4) @(negedge clk); ready = 1; repeat (2) @(negedge clk);
    // Scenario 2 (FAIL): reset again, ready stays 0 for 12 cycles
    rst = 1; ready = 0; repeat (2) @(negedge clk);
    rst = 0; repeat (12) @(negedge clk);
    $finish;
  end
endmodule
