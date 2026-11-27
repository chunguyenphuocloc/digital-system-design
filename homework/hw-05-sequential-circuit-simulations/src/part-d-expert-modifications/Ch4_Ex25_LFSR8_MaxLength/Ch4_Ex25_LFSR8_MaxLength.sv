`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 4 (Ex. 25): 8-bit Maximal-Length LFSR (x^8 + x^6 + x^5 + x^4 + 1)
module lfsr8_max (input clk, input s, output reg [7:0] q);
  wire fb = q[7] ^ q[5] ^ q[4] ^ q[3];
  initial q = 8'hFF;
  always @(posedge clk) begin
    if (s) q <= 8'hFF;
    else   q <= {q[6:0], fb};
  end
endmodule

module tb;
  reg clk, s; wire [7:0] q; integer i, errors = 0;
  lfsr8_max dut (.clk(clk), .s(s), .q(q));
  initial clk = 0; always #5 clk = ~clk;
  initial begin
    $display("=== Part D Ch4 Ex25: 8-bit Maximal-Length LFSR (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    s = 1; @(posedge clk); #1; s = 0;
    for (i = 1; i <= 255; i = i + 1) begin
      @(posedge clk); #1;
      if (i <= 8 || i == 255)
        $display("step %03d | q = %02h (%b)", i, q, q);
      if (i < 255 && q == 8'hFF) errors = errors + 1;
    end
    if (q !== 8'hFF) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch4_Ex25: period=255 verified, %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
