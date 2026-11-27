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
reg a, b, c, d;
  reg [1:0] s;
  wire o_gate, o_df, o_bh;
  integer errors, k, seed;

  mux4_tristate_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux4_tristate_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux4_tristate_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((o_gate !== o_df) || (o_df !== o_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, o_gate, o_df, o_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | s=%b dcba=%b%b%b%b | o_gate=%b o_df=%b o_bh=%b | %s",
                 $time, s, d, c, b, a, o_gate, o_df, o_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 28 | 4-to-1 MUX (tri-state buffers)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs          | gate / dataflow / behavioral | check");

    {d,c,b,a} = 4'b1010;
    for (k = 0; k < 4; k = k + 1) begin s = k[1:0]; #10; check("SEL"); end
    {d,c,b,a} = 4'b0101;
    for (k = 0; k < 4; k = k + 1) begin s = k[1:0]; #10; check("SEL"); end

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {s, d, c, b, a} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 28: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 28: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
