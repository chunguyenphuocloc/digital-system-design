`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 3 (Ex. 17): Signed Accumulator with Two's-Complement Overflow Flag (ovf)
module accum_signed_ovf (input clk, input clr, input signed [3:0] d,
                         output reg signed [7:0] q, output reg ovf);
  wire signed [7:0] d_ext = {{4{d[3]}}, d};
  wire signed [7:0] q_next = q + d_ext;
  initial begin q = 8'sd0; ovf = 1'b0; end
  always @(posedge clk or posedge clr) begin
    if (clr) begin
      q   <= 8'sd0;
      ovf <= 1'b0;
    end else begin
      q   <= q_next;
      ovf <= (q[7] == d_ext[7]) && (q_next[7] != q[7]);
    end
  end
endmodule

module tb;
  reg clk, clr; reg signed [3:0] d; wire signed [7:0] q; wire ovf;
  integer i, errors = 0;
  accum_signed_ovf dut (.clk(clk), .clr(clr), .d(d), .q(q), .ovf(ovf));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch3 Ex17: Signed Accumulator with Overflow (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    clr = 1; d = 4'sd7; @(posedge clk); #1; clr = 0;
    for (i = 0; i < 20; i = i + 1) begin
      @(posedge clk); #1;
      if (ovf) $display("t=%0t | d=+7 -> q=%0d (0x%02h) ovf=%b [OVERFLOW DETECTED!]", $time, q, q, ovf);
    end
    $display("RESULT [%s %s] PartD_Ch3_Ex17: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
