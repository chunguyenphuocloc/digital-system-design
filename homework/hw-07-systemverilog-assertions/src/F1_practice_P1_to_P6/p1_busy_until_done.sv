// Part F1 - P1: When start is high, busy must be high in the next cycle and stay high until done.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1, start = 0, busy = 0, done = 0;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P1_BUSY: assert property (@(posedge clk) disable iff (rst) start |=> busy until_with done)
             else $display("  cycle %2d: P1_BUSY FAIL (busy dropped before done)", cyc());
  C1_BUSY: cover  property (@(posedge clk) disable iff (rst) start ##1 busy[*2] ##0 done)
             $display("  cycle %2d: P1_BUSY PASS (cover hit)", cyc());

  task automatic tick(logic s, b, d); @(negedge clk) {start, busy, done} = {s, b, d}; endtask
  initial begin
    $display("=== F1 P1: start |=> busy until_with done ===");
    repeat (2) @(negedge clk); rst = 0;
    // Pass: start -> busy -> busy&done
    tick(1,0,0); tick(0,1,0); tick(0,1,1); tick(0,0,0);
    // Fail: start -> busy -> busy drops before done
    tick(1,0,0); tick(0,1,0); tick(0,0,0); tick(0,0,1); tick(0,0,0);
    $finish;
  end
endmodule
