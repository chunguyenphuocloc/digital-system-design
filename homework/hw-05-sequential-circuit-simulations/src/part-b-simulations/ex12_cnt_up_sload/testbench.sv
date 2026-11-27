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
reg clk, sload;
  reg [7:0] d;
  wire [7:0] q_gate, q_df, q_bh;
  integer errors, i, seed;

  cnt_up_sload_gate     u_gate (.clk(clk), .sload(sload), .d(d), .q(q_gate));
  cnt_up_sload_dataflow u_df   (.clk(clk), .sload(sload), .d(d), .q(q_df));
  cnt_up_sload_behav    u_bh   (.clk(clk), .sload(sload), .d(d), .q(q_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((q_gate !== q_df) || (q_df !== q_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, q_gate, q_df, q_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | sload=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s",
                 $time, sload, d, q_gate, q_df, q_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 12 | 8-bit up counter with sync load");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs        | gate / dataflow / behavioral | check");

    sload = 1; d = 8'h50; @(posedge clk); check("SLOAD");
    sload = 0;
    for (i = 0; i < 4; i = i + 1) begin @(posedge clk); check("CNT"); end

    seed = `ID_NUM;
    for (i = 0; i < 4 + (`ID_SEED % 5); i = i + 1) begin
      d = $random(seed);
      sload = (i % 3 == 0);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 12: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 12: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
