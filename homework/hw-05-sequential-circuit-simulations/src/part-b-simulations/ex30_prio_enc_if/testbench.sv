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
reg [7:0] sel;
  wire [2:0] c_gate, c_df, c_bh;
  integer errors, k, seed;

  prio_enc_if_gate     u_gate (.sel(sel), .code(c_gate));
  prio_enc_if_dataflow u_df   (.sel(sel), .code(c_df));
  prio_enc_if_behav    u_bh   (.sel(sel), .code(c_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((c_gate !== c_df) || (c_df !== c_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, c_gate, c_df, c_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | sel=%b | code_gate=%b code_df=%b code_bh=%b | %s",
                 $time, sel, c_gate, c_df, c_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 30 | 8-to-3 priority encoder (if-else)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | input         | gate / dataflow / behavioral | check");

    for (k = 0; k < 8; k = k + 1) begin
      sel = 8'b0000_0001 << k; #10; check("ONEHOT");
    end
    sel = 8'b0000_0000; #10; check("ZERO");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      sel = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 30: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 30: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
