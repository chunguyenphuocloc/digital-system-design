// Example 06: disable iff and Reset
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module counter (input logic clk, rst, en, output logic [3:0] q);
  always_ff @(posedge clk or posedge rst)
    if (rst)     q <= 4'd0;
    else if (en) q <= q + 4'd1;
endmodule

module tb;
  logic       clk = 0, rst = 1, en = 0;
  logic [3:0] q;
  int         no_rst_fails = 0, rst_fails = 0;
  always #5 clk = ~clk;

  counter dut (.*);

  function int cyc();
    return int'(($time + 5) / 10);
  endfunction

  P_NO_RST : assert property (@(posedge clk) en |=> q == 4'($past(q) + 1))
               else begin
                 no_rst_fails++;
                 $display("  cycle %2d: P_NO_RST FAIL (q=%0d, $past(q)=%0d, rst=%b)", cyc(), q, $past(q), rst);
               end
  P_RST    : assert property (@(posedge clk) disable iff (rst || !en) en |=> q == 4'($past(q) + 1))
               else begin
                 rst_fails++;
                 $display("  cycle %2d: P_RST FAIL (q=%0d, $past(q)=%0d)", cyc(), q, $past(q));
               end
  P_AFTER  : assert property (@(posedge clk) $fell(rst) |-> q == 0)
               else $display("  cycle %2d: P_AFTER FAIL (q=%0d)", cyc(), q);
  C_AFTER  : cover  property (@(posedge clk) $fell(rst) ##0 q == 0)
               $display("  cycle %2d: cover: reset released, q = %0d", cyc(), q);

  always @(posedge clk)
    $display("cycle %2d | rst=%b en=%b q=%2d", cyc(), rst, en, q);

  initial begin
    $display("=== Example 06: disable iff and Reset (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    // Reset 2 cycles (cycles 1, 2)
    rst = 1; en = 0;
    repeat (2) @(negedge clk);
    // Release reset at cycle 3; count 6 cycles (cycles 3..8)
    rst = 0; en = 1;
    repeat (6) @(negedge clk);
    // 1-cycle reset pulse at cycle 9 while en = 1!
    rst = 1; en = 1;
    @(negedge clk);
    // Release reset at cycle 10; continue 2 cycles
    rst = 0; en = 1;
    repeat (3) @(negedge clk);
    $display("SUMMARY: P_NO_RST fails=%0d, P_RST fails=%0d", no_rst_fails, rst_fails);
    $finish;
  end
endmodule
