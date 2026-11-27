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
  reg signed [3:0] d;
  wire signed [7:0] q_gate, q_df, q_bh;
  integer errors, i, seed;

  accum_signed_gate     u_gate (.clk(clk), .clr(clr), .d(d), .q(q_gate));
  accum_signed_dataflow u_df   (.clk(clk), .clr(clr), .d(d), .q(q_df));
  accum_signed_behav    u_bh   (.clk(clk), .clr(clr), .d(d), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | clr=%b d=%h(%0d) | q_gate=%h(%0d) q_df=%h q_bh=%h | %s",
                 $time, clr, d, d, q_gate, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 17 | 8-bit signed accumulator");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs           | gate / dataflow / behavioral | check");

    clr = 1; d = 4'b1101; @(posedge clk); check("CLR");
    clr = 0; d = 4'b1101;
    for (i = 0; i < 3; i = i + 1) begin @(posedge clk); check("ACC-3"); end
    d = 4'b0101; @(posedge clk); check("ACC+5");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      d = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 17: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 17: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
