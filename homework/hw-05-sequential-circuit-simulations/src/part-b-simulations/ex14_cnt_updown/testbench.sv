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
reg clk, clr, up_down;
  wire [7:0] q_gate, q_df, q_bh;
  integer errors, i, seed;

  cnt_updown_gate     u_gate (.clk(clk), .clr(clr), .up_down(up_down), .q(q_gate));
  cnt_updown_dataflow u_df   (.clk(clk), .clr(clr), .up_down(up_down), .q(q_df));
  cnt_updown_behav    u_bh   (.clk(clk), .clr(clr), .up_down(up_down), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | clr=%b ud=%b | q_gate=%h q_df=%h q_bh=%h | %s",
                 $time, clr, up_down, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 14 | 8-bit reversible up/down counter");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs     | gate / dataflow / behavioral | check");

    clr = 1; up_down = 1; @(posedge clk); check("CLR");
    clr = 0; up_down = 1; @(posedge clk); check("UP1");
    up_down = 1;          @(posedge clk); check("UP2");
    up_down = 0;          @(posedge clk); check("DN1");
    up_down = 0;          @(posedge clk); check("DN2");

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      up_down = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 14: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 14: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
