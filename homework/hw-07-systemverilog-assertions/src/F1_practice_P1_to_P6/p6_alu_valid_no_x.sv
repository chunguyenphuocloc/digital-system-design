// Part F1 - P6: ALU valid_out is high one cycle after valid_in, and result is never X when valid_out is high.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1, valid_in = 0, valid_out = 0;
  logic [8:0] result = 9'd0;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P6_LAT : assert property (@(posedge clk) disable iff (rst) valid_in |=> valid_out)
             else $display("  cycle %2d: P6_LAT FAIL (valid_out=%b 1 cycle after valid_in)", cyc(), valid_out);
  P6_NOX : assert property (@(posedge clk) disable iff (rst) valid_out |-> !$isunknown(result))
             else $display("  cycle %2d: P6_NOX FAIL (result=%b has X/Z)", cyc(), result);
  C6_OK  : cover  property (@(posedge clk) disable iff (rst) valid_in ##1 (valid_out && !$isunknown(result)))
             $display("  cycle %2d: P6 PASS (valid_in -> valid_out with known result=%0d)", cyc(), result);

  task automatic tick(logic vi, logic vo, logic [8:0] res);
    @(negedge clk) begin valid_in = vi; valid_out = vo; result = res; end
  endtask
  initial begin
    $display("=== F1 P6: valid_in |=> valid_out && valid_out |-> !$isunknown(result) ===");
    repeat (2) @(negedge clk); rst = 0;
    tick(1, 0, 9'd0); tick(0, 1, 9'd42); tick(0, 0, 9'd0); // PASS
    tick(1, 0, 9'd0); tick(0, 0, 9'd0);  tick(0, 0, 9'd0); // FAIL P6_LAT (valid_out missing)
    $finish;
  end
endmodule
