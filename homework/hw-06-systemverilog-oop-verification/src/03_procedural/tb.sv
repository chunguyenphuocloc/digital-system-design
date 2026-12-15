// Example 03 TB: Procedural Code & Race-Free Verification
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic       clk = 0;
  logic       rst_n = 0;
  logic       en = 0, up = 1;
  logic [3:0] count;
  logic       at_max;

  logic [3:0] ref_cnt = '0;
  int         errs = 0;

  always #5 clk = ~clk;

  counter #(.W(4)) dut (.*);

  function automatic logic [3:0] model(logic [3:0] cur, logic e, logic u);
    if (!e) return cur;
    return u ? (cur + 4'd1) : (cur - 4'd1);
  endfunction

  function automatic void show(string msg = "state");
    $display("t=%0t ns | %-8s | count=%2d | at_max=%b | errs=%0d", $time, msg, count, at_max, errs);
  endfunction

  task automatic step(input logic e, input logic u, ref int err_cnt);
    @(negedge clk);
    en = e; up = u;
    ref_cnt = model(ref_cnt, e, u);
    @(posedge clk);
    #1;
    if (count !== ref_cnt) begin
      err_cnt++;
      $display("  MISMATCH t=%0t: got=%0d exp=%0d", $time, count, ref_cnt);
    end
  endtask

  initial begin
    $display("=== Example 03: Procedural Code (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    rst_n = 0; en = 0; up = 1; ref_cnt = '0;
    repeat (2) @(posedge clk);
    #1; show("reset");
    @(negedge clk) rst_n = 1;

    repeat (4)  step(1, 1, errs);
    show("4x up");

    repeat (12) step(1, 1, errs);
    show("16x up");

    repeat (2)  step(1, 0, errs);
    show("down");

    repeat (2)  step(0, 0, errs);
    show("hold");

    $display("RESULT: errs = %0d -> %s", errs, (errs == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
