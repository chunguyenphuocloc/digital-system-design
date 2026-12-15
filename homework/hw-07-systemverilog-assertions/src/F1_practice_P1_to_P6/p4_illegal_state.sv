// Part F1 - P4: The 2-bit state never takes the value 2'b11.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1;
  logic [1:0] state = 2'b00;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P4_STATE: assert property (@(posedge clk) disable iff (rst) state != 2'b11)
              else $display("  cycle %2d: P4_STATE FAIL (illegal state=%b)", cyc(), state);
  C4_LEGAL: cover  property (@(posedge clk) disable iff (rst) state == 2'b10)
              $display("  cycle %2d: P4_STATE PASS (legal state 2'b10 covered)", cyc());

  initial begin
    $display("=== F1 P4: state != 2'b11 ===");
    repeat (2) @(negedge clk); rst = 0;
    @(negedge clk) state = 2'b00;
    @(negedge clk) state = 2'b01;
    @(negedge clk) state = 2'b10; // PASS
    @(negedge clk) state = 2'b11; // FAIL
    @(negedge clk) state = 2'b00;
    $finish;
  end
endmodule
