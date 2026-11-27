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
  wire so_gate, so_df, so_bh;
  integer errors, i, seed;

  sreg_32bit_gate     u_gate (.clk(clk), .si(si), .so(so_gate));
  sreg_32bit_dataflow u_df   (.clk(clk), .si(si), .so(so_df));
  sreg_32bit_behav    u_bh   (.clk(clk), .si(si), .so(so_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((so_gate !== so_df) || (so_df !== so_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, so_gate, so_df, so_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | si=%b | so_gate=%b so_df=%b so_bh=%b | %s",
                 $time, si, so_gate, so_df, so_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 19 | 32-bit SISO shift register");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | in   | gate / dataflow / behavioral | check");

    si = 1; @(posedge clk); #1;
    si = 0;
    for (i = 0; i < 31; i = i + 1) begin @(posedge clk); #1; end
    check("EDGE32");
    @(posedge clk); check("EDGE33");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      si = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 19: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 19: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
