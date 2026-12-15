// Part F1 - P5: A write to address 0 is followed, 2 cycles later, by irq high for exactly one cycle.
`timescale 1ns/1ns
module tb;
  logic clk = 0, rst = 1, wr = 0, irq = 0;
  logic [3:0] addr = 0;
  always #5 clk = ~clk;
  function int cyc(); return int'(($time + 5) / 10); endfunction

  P5_IRQ: assert property (@(posedge clk) disable iff (rst) (wr && addr == 4'd0) |-> ##2 irq ##1 !irq)
            else $display("  cycle %2d: P5_IRQ FAIL (irq=%b)", cyc(), irq);
  C5_IRQ: cover  property (@(posedge clk) disable iff (rst) (wr && addr == 4'd0) ##2 irq ##1 !irq)
            $display("  cycle %2d: P5_IRQ PASS (cover hit)", cyc());

  task automatic tick(logic w, logic [3:0] a, logic i); @(negedge clk) begin wr=w; addr=a; irq=i; end endtask
  initial begin
    $display("=== F1 P5: (wr && addr==0) |-> ##2 irq ##1 !irq ===");
    repeat (2) @(negedge clk); rst = 0;
    // PASS: 1-cycle irq 2 clocks after write to addr 0
    tick(1,0,0); tick(0,0,0); tick(0,0,1); tick(0,0,0);
    // FAIL: 2-cycle irq pulse
    tick(1,0,0); tick(0,0,0); tick(0,0,1); tick(0,0,1); tick(0,0,0);
    $finish;
  end
endmodule
