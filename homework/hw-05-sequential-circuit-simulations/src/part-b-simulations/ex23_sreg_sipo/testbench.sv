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
reg clk, si;
  wire [7:0] po_gate, po_df, po_bh;
  integer errors, i, seed;

  sreg_sipo_gate     u_gate (.clk(clk), .si(si), .po(po_gate));
  sreg_sipo_dataflow u_df   (.clk(clk), .si(si), .po(po_df));
  sreg_sipo_behav    u_bh   (.clk(clk), .si(si), .po(po_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((po_gate !== po_df) || (po_df !== po_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, po_gate, po_df, po_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | si=%b | po_gate=%h po_df=%h po_bh=%h | %s",
                 $time, si, po_gate, po_df, po_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 23 | 8-bit SIPO shift register");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | in   | gate / dataflow / behavioral | check");

    si = 1; @(posedge clk); check("SH1");
    si = 0; @(posedge clk); check("SH0");
    si = 1; @(posedge clk); check("SH1");
    si = 1; @(posedge clk); check("SH1");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      si = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 23: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 23: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
