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
reg clk, s, si;
  wire so_gate, so_df, so_bh;
  integer errors, i, seed;

  sreg_apreset_gate     u_gate (.clk(clk), .s(s), .si(si), .so(so_gate));
  sreg_apreset_dataflow u_df   (.clk(clk), .s(s), .si(si), .so(so_df));
  sreg_apreset_behav    u_bh   (.clk(clk), .s(s), .si(si), .so(so_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((so_gate !== so_df) || (so_df !== so_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, so_gate, so_df, so_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | s=%b si=%b | so_gate=%b so_df=%b so_bh=%b | %s",
                 $time, s, si, so_gate, so_df, so_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 21 | 8-bit SISO shift reg with async preset");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs   | gate / dataflow / behavioral | check");

    s = 1; si = 0; @(posedge clk); check("PRESET");
    s = 0; si = 0;
    for (i = 0; i < 8; i = i + 1) begin @(posedge clk); check("SH0"); end

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      si = $random(seed);
      s = (i == 2);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 21: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 21: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
