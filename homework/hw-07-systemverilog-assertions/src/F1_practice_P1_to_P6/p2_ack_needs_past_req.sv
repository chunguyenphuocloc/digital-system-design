// Part F1 - P2: ack never comes without a req in the previous cycle.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1, req = 0, ack = 0;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P2_ACK: assert property (@(posedge clk) disable iff (rst) ack |-> $past(req))
            else $display("  cycle %2d: P2_ACK FAIL (ack=1 without $past(req))", cyc());
  C2_ACK: cover  property (@(posedge clk) disable iff (rst) req ##1 ack)
            $display("  cycle %2d: P2_ACK PASS (cover hit)", cyc());

  task automatic tick(logic r, a); @(negedge clk) {req, ack} = {r, a}; endtask
  initial begin
    $display("=== F1 P2: ack |-> $past(req) ===");
    repeat (2) @(negedge clk); rst = 0;
    tick(1,0); tick(0,1); tick(0,0); // PASS
    tick(0,0); tick(0,1); tick(0,0); // FAIL (spurious ack)
    $finish;
  end
endmodule
