// Example 07: Sequence Operators (and, or, intersect, throughout, first_match)
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic clk = 0, a = 0, b = 0, c = 0, d = 0, en = 0;
  int n_and = 0, n_or = 0, n_inter = 0, n_thr = 0, n_first = 0;
  always #5 clk = ~clk;

  function int cyc();
    return int'(($time + 5) / 10);
  endfunction

  sequence s1; a ##1 b; endsequence   // length 2
  sequence s2; a ##2 c; endsequence   // length 3

  C_AND   : cover property (@(posedge clk) s1 and s2)
              begin n_and++;   $display("  cycle %2d: C_AND match", cyc()); end
  C_OR    : cover property (@(posedge clk) s1 or s2)
              begin n_or++;    $display("  cycle %2d: C_OR match", cyc()); end
  C_INTER : cover property (@(posedge clk) (a ##[1:3] d) intersect (a ##2 c))
              begin n_inter++; $display("  cycle %2d: C_INTER match", cyc()); end
  C_THR   : cover property (@(posedge clk) en throughout (a ##1 b ##1 c))
              begin n_thr++;   $display("  cycle %2d: C_THR match", cyc()); end
  C_FIRST : cover property (@(posedge clk) first_match(a ##[1:4] c))
              begin n_first++; $display("  cycle %2d: C_FIRST match", cyc()); end

  task automatic t(logic av, bv, cv, dv, env);
    @(negedge clk);
    a = av; b = bv; c = cv; d = dv; en = env;
  endtask

  initial begin
    $display("=== Example 07: Sequence Operators (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    // cycle 1: idle
    // cycle: 2 3 4 5 6 7 8 9
    // a    : 1 0 0 0 0 0 0 0
    // b    : 0 1 0 0 0 0 0 0
    // c    : 0 0 1 0 1 0 0 0
    // d    : 0 0 1 0 0 0 0 0
    // en   : 1 1 1 1 0 0 0 0
    t(1,0,0,0,1); // cyc 2
    t(0,1,0,1,1); // cyc 3: d=1!
    t(0,0,1,0,1); // cyc 4: d=0!
    t(0,0,0,0,1); // cyc 5
    t(0,0,1,0,0); // cyc 6
    t(0,0,0,0,0); // cyc 7
    t(0,0,0,0,0); // cyc 8
    t(0,0,0,0,0); // cyc 9
    $display("matches: and=%0d or=%0d intersect=%0d throughout=%0d first_match=%0d",
             n_and, n_or, n_inter, n_thr, n_first);
    $finish;
  end
endmodule
