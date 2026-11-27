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
reg g, d;
  wire q_gate, q_df, q_bh;
  integer errors, i, seed;

  latch_1bit_gate     u_gate (.g(g), .d(d), .q(q_gate));
  latch_1bit_dataflow u_df   (.g(g), .d(d), .q(q_df));
  latch_1bit_behav    u_bh   (.g(g), .d(d), .q(q_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | g=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s",
                 $time, g, d, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 6 | 1-bit level-sensitive D latch");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs  | gate / dataflow / behavioral | check");

    g = 1; d = 0; #10; check("TRANSP0");
    g = 1; d = 1; #10; check("TRANSP1");
    g = 0; d = 0; #10; check("HOLD1");
    g = 0; d = 1; #10; check("HOLD1");
    g = 1; d = 0; #10; check("TRANSP0");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      {g, d} = $random(seed);
      #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 6: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 6: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
