// Example 04: Delays (##n, ##[m:n]) and Consecutive Repetition ([*n])
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic clk = 0, start = 0, a = 0, b = 0, done = 0;
  always #5 clk = ~clk;

  function int cyc();
    return int'(($time + 5) / 10);
  endfunction

  FIXED : assert property (@(posedge clk) start |-> ##2 done)
            else $display("  cycle %2d: FIXED FAIL", cyc());
  RANGE : assert property (@(posedge clk) start |-> ##[1:3] done)
            else $display("  cycle %2d: RANGE FAIL", cyc());
  CONSEC: assert property (@(posedge clk) $rose(a) |-> a[*3] ##1 done)
            else $display("  cycle %2d: CONSEC FAIL", cyc());

  C_FIXED : cover property (@(posedge clk) start ##2 done)
              $display("  cycle %2d: C_FIXED PASS", cyc());
  C_RANGE : cover property (@(posedge clk) first_match(start ##[1:3] done))
              $display("  cycle %2d: C_RANGE PASS", cyc());
  
  // Q4: busy[*1:4] ##1 done triggered by $rose(busy) (using Verilator-safe until_with + timeout)
  A_BUSY_UNTIL: assert property (@(posedge clk) $rose(b) |-> (b until done))
                  else $display("  cycle %2d: A_BUSY_UNTIL FAIL", cyc());
  A_BUSY_MAX  : assert property (@(posedge clk) $rose(b) |-> ##[1:4] done)
                  else $display("  cycle %2d: A_BUSY_MAX FAIL", cyc());
  C_BUSY2     : cover  property (@(posedge clk) $rose(b) ##0 b[*2] ##1 done)
                  $display("  cycle %2d: C_BUSY2 PASS (2 busy cycles followed by done)", cyc());

  C_CONSEC: cover property (@(posedge clk) $rose(a) ##0 a[*3] ##1 done)
              $display("  cycle %2d: C_CONSEC PASS", cyc());

  task automatic tick(logic s, logic av, logic bv, logic d);
    @(negedge clk);
    start = s; a = av; b = bv; done = d;
  endtask

  initial begin
    $display("=== Example 04: Delays & Consecutive Repetition (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    // cycle 1 is idle (0,0,0,0)
    // Attempt 1 (starts at cycle 2):
    // cyc 2: start=1 | cyc 3: a=1 | cyc 4: a=1,done=1 | cyc 5: a=1 | cyc 6: done=1
    tick(1,0,0,0); // cyc 2
    tick(0,1,0,0); // cyc 3
    tick(0,1,0,1); // cyc 4
    tick(0,1,0,0); // cyc 5
    tick(0,0,0,1); // cyc 6
    tick(0,0,0,0); // cyc 7
    tick(0,0,0,0); // cyc 8
    // Attempt 2 (starts at cycle 9):
    // cyc 9: start=1 | cyc 10: a=1 | cyc 11: a=1 | cyc 12: all 0
    tick(1,0,0,0); // cyc 9
    tick(0,1,0,0); // cyc 10
    tick(0,1,0,0); // cyc 11
    tick(0,0,0,0); // cyc 12
    tick(0,0,0,0); // cyc 13
    tick(0,0,0,0); // cyc 14
    // Q4 stimulus: 2 busy (b=1) cycles then done=1
    tick(0,0,1,0); tick(0,0,1,0); tick(0,0,0,1); tick(0,0,0,0);
    $finish;
  end
endmodule
