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
reg [2:0] s;
  wire [7:0] res_gate, res_df, res_bh;
  integer errors, k, seed;

  decoder_3to8_gate     u_gate (.s(s), .res(res_gate));
  decoder_3to8_dataflow u_df   (.s(s), .res(res_df));
  decoder_3to8_behav    u_bh   (.s(s), .res(res_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((res_gate !== res_df) || (res_df !== res_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, res_gate, res_df, res_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | s=%b | res_gate=%b res_df=%b res_bh=%b | %s",
                 $time, s, res_gate, res_df, res_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 29 | 3-to-8 active-LOW decoder");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | in    | gate / dataflow / behavioral         | check");

    for (k = 0; k < 8; k = k + 1) begin
      s = k[2:0]; #10; check("DEC");
    end

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      s = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 29: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 29: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
