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
reg clk, clr;
  wire signed [7:0] q_gate, q_df, q_bh;
  integer errors, i, seed;

  cnt_signed_gate     u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_signed_dataflow u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_signed_behav    u_bh   (.clk(clk), .clr(clr), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%0d df=%0d bh=%0d", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | clr=%b | q_gate=%h(%0d) q_df=%h q_bh=%h | %s",
                 $time, clr, q_gate, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 15 | 8-bit signed up counter");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | in    | gate / dataflow / behavioral | check");

    clr = 1; @(posedge clk); check("CLR");
    clr = 0;
    for (i = 0; i < 4; i = i + 1) begin @(posedge clk); check("CNT"); end

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      clr = ($random(seed) & 7) == 0;
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 15: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 15: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
