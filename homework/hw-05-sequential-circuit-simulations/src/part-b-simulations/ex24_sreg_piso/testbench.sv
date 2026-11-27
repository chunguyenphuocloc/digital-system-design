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
reg clk, aload;
  reg [7:0] d;
  wire so_gate, so_df, so_bh;
  integer errors, i, seed;

  sreg_piso_gate     u_gate (.clk(clk), .aload(aload), .d(d), .so(so_gate));
  sreg_piso_dataflow u_df   (.clk(clk), .aload(aload), .d(d), .so(so_df));
  sreg_piso_behav    u_bh   (.clk(clk), .aload(aload), .d(d), .so(so_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((so_gate !== so_df) || (so_df !== so_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, so_gate, so_df, so_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | aload=%b d=%h | so_gate=%b so_df=%b so_bh=%b | %s",
                 $time, aload, d, so_gate, so_df, so_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 24 | 8-bit PISO shift register");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs        | gate / dataflow / behavioral | check");

    aload = 1; d = 8'hA5; @(posedge clk); check("LOAD");
    aload = 0;
    for (i = 0; i < 8; i = i + 1) begin @(posedge clk); check("SHFT"); end

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      d = $random(seed);
      aload = (i == 0);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 24: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 24: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
