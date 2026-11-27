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
reg d, clk, clr;
  wire q_gate, q_df, q_bh;
  integer errors, i, seed;

  dff_areset_gate     u_gate (.d(d), .clk(clk), .clr(clr), .q(q_gate));
  dff_areset_dataflow u_df   (.d(d), .clk(clk), .clr(clr), .q(q_df));
  dff_areset_behav    u_bh   (.d(d), .clk(clk), .clr(clr), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | clr=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s",
                 $time, clr, d, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 3 | D flip-flop with asynchronous reset");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs    | gate / dataflow / behavioral | check");

    clr = 1; d = 1; @(posedge clk); check("OK");
    clr = 0; d = 1; @(posedge clk); check("OK");
    #3 clr = 1; check("ASYNC");
    #2 clr = 0; d = 0; @(posedge clk); check("OK");
    d = 1; @(posedge clk); check("OK");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      {clr, d} = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 3: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 3: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
