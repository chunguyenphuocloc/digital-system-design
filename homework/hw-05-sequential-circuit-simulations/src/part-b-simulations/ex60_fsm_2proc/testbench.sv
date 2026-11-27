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
reg clk, reset, x1;
  wire o_gate, o_df, o_bh;
  integer errors, k, seed;

  fsm_2proc_gate     u_gate (.clk(clk), .reset(reset), .x1(x1), .outp(o_gate));
  fsm_2proc_dataflow u_df   (.clk(clk), .reset(reset), .x1(x1), .outp(o_df));
  fsm_2proc_behav    u_bh   (.clk(clk), .reset(reset), .x1(x1), .outp(o_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((o_gate !== o_df) || (o_df !== o_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, o_gate, o_df, o_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | rst=%b x1=%b | outp_gate=%b outp_df=%b outp_bh=%b | %s",
                 $time, reset, x1, o_gate, o_df, o_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 60 | 4-state Moore FSM (2 processes)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs     | gate / dataflow / behavioral | check");

    reset = 1; x1 = 1; @(posedge clk); check("RST");
    reset = 0; x1 = 1; @(posedge clk); check("S1->S2");
    @(posedge clk); check("S2->S4");
    @(posedge clk); check("S4->S1");
    x1 = 0; @(posedge clk); check("S1->S3");
    @(posedge clk); check("S3->S4");
    @(posedge clk); check("S4->S1");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      x1 = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 60: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 60: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
