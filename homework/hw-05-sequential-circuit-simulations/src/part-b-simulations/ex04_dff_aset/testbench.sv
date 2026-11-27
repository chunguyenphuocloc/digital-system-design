`timescale 1ns/1ns
// =============================================================================
//  STUDENT IDENTIFICATION (mandatory — DSD Homework 5 Section 2.1)
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45
// =============================================================================

module tb;
reg d, clk, pre;
  wire q_gate, q_df, q_bh;
  integer errors, i, seed;

  dff_aset_gate     u_gate (.d(d), .clk(clk), .pre(pre), .q(q_gate));
  dff_aset_dataflow u_df   (.d(d), .clk(clk), .pre(pre), .q(q_df));
  dff_aset_behav    u_bh   (.d(d), .clk(clk), .pre(pre), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | pre=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s",
                 $time, pre, d, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 4 | D flip-flop with asynchronous preset");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs    | gate / dataflow / behavioral | check");

    pre = 1; d = 0; @(posedge clk); check("OK");
    pre = 0; d = 0; @(posedge clk); check("OK");
    #3 pre = 1; check("ASYNC");
    #2 pre = 0; d = 0; @(posedge clk); check("OK");
    d = 1; @(posedge clk); check("OK");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      {pre, d} = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 4: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 4: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
