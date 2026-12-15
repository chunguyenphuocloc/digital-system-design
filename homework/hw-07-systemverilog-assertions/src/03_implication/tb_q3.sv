// Example 03: Overlapped (|->) vs Non-Overlapped (|=>) Implication & Vacuity
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic clk = 0, a = 0, b = 0;
  always #5 clk = ~clk;

  function int cyc();
    return int'(($time + 5) / 10);
  endfunction

  P_OVERLAP: assert property (@(posedge clk) a |-> b)
               $display("  cycle %2d: P_OVERLAP pass (incl. vacuous!)", cyc());
               else $display("  cycle %2d: a |-> b  FAIL", cyc());
  P_NEXT:    assert property (@(posedge clk) a |=> b)
               else $display("  cycle %2d: a |=> b  FAIL", cyc());
  C_OVERLAP: cover property (@(posedge clk) a ##0 b)
               $display("  cycle %2d: a |-> b  real pass", cyc());
  C_NEXT:    cover property (@(posedge clk) a ##1 b)
               $display("  cycle %2d: a |=> b  real pass", cyc());

  //   cycle:  2 3 4 5 6 7
  //   a    :  0 1 1 0 1 0
  //   b    :  0 1 0 1 1 0
  bit [5:0] A = 6'b011010;
  bit [5:0] B = 6'b010110;

  initial begin
    $display("=== Example 03: Implication & Vacuity (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    for (int i = 5; i >= 0; i--) begin
      @(negedge clk);
      a = A[i]; b = B[i];
      $display("drive cycle %2d: a=%b b=%b", cyc() + 1, a, b);
    end
    @(negedge clk) begin a = 0; b = 0; end
    repeat (2) @(negedge clk);
    $finish;
  end
endmodule
