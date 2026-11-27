`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 3 (Ex. 9): Modulo-10 (BCD) Up Counter with Terminal Count (tc)
module cnt_bcd_mod10 (input clk, input clr, output reg [7:0] q, output tc);
  initial q = 8'd0;
  assign tc = (q == 8'd9);
  always @(posedge clk or posedge clr) begin
    if (clr)            q <= 8'd0;
    else if (q == 8'd9) q <= 8'd0;
    else                q <= q + 8'd1;
  end
endmodule

module tb;
  reg clk, clr; wire [7:0] q; wire tc; integer i, errors = 0;
  cnt_bcd_mod10 dut (.clk(clk), .clr(clr), .q(q), .tc(tc));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch3 Ex09: Modulo-10 BCD Counter (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    clr = 1; @(posedge clk); #1; clr = 0;
    for (i = 0; i < 12; i = i + 1) begin
      @(posedge clk); #1;
      $display("cycle %02d | q=%0d (0x%02h) tc=%b", i+1, q, q, tc);
      if (q > 8'd9) errors = errors + 1;
    end
    $display("RESULT [%s %s] PartD_Ch3_Ex09: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
