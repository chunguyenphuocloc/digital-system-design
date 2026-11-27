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
reg [7:0] d;
  reg clk, ce, clr;
  wire [7:0] q_gate, q_df, q_bh;
  integer errors, i, seed;

  reg8_ce_gate     u_gate (.d(d), .clk(clk), .ce(ce), .clr(clr), .q(q_gate));
  reg8_ce_dataflow u_df   (.d(d), .clk(clk), .ce(ce), .clr(clr), .q(q_df));
  reg8_ce_behav    u_bh   (.d(d), .clk(clk), .ce(ce), .clr(clr), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | clr=%b ce=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s",
                 $time, clr, ce, d, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 5 | 8-bit register with clock enable");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs            | gate / dataflow / behavioral | check");

    clr = 1; ce = 0; d = 8'hA5; @(posedge clk); check("OK");
    clr = 0; ce = 1; d = 8'hA5; @(posedge clk); check("OK");
    ce = 0; d = 8'h3C;          @(posedge clk); check("HOLD");
    ce = 1; d = 8'h3C;          @(posedge clk); check("LOAD");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      {ce, d} = $random(seed);
      clr = 1'b0;
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 5: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 5: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
