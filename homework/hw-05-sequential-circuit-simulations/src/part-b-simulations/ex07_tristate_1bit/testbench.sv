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
reg i_in, t;
  wire o_gate, o_df, o_bh;
  integer errors, k, seed;

  tristate_1bit_gate     u_gate (.i(i_in), .t(t), .o(o_gate));
  tristate_1bit_dataflow u_df   (.i(i_in), .t(t), .o(o_df));
  tristate_1bit_behav    u_bh   (.i(i_in), .t(t), .o(o_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((o_gate !== o_df) || (o_df !== o_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, o_gate, o_df, o_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | t=%b i=%b | o_gate=%b o_df=%b o_bh=%b | %s",
                 $time, t, i_in, o_gate, o_df, o_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 7 | 1-bit tri-state buffer (bufif0)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs  | gate / dataflow / behavioral | check");

    for (k = 0; k < 4; k = k + 1) begin
      {t, i_in} = k[1:0]; #10; check("OK");
    end

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {t, i_in} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 7: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 7: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
