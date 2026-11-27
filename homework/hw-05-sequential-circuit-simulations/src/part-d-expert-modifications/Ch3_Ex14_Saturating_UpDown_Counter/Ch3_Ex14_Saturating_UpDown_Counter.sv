`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 3 (Ex. 14): 8-bit Up/Down Counter with Saturation Mode (sat)
module cnt_updown_sat (input clk, input clr, input up_down, input sat, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk or posedge clr) begin
    if (clr) q <= 8'h00;
    else if (up_down) begin
      if (sat && (q == 8'hFF)) q <= 8'hFF;
      else                     q <= q + 8'd1;
    end else begin
      if (sat && (q == 8'h00)) q <= 8'h00;
      else                     q <= q - 8'd1;
    end
  end
endmodule

module tb;
  reg clk, clr, up_down, sat; wire [7:0] q; integer errors = 0;
  cnt_updown_sat dut (.clk(clk), .clr(clr), .up_down(up_down), .sat(sat), .q(q));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch3 Ex14: Saturating Up/Down Counter (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    clr = 1; sat = 1; up_down = 0; @(posedge clk); #1; clr = 0;
    @(posedge clk); #1;
    $display("Count down at 00 with sat=1 -> q=%02h (saturates at 00!)", q);
    if (q !== 8'h00) errors = errors + 1;
    sat = 0; @(posedge clk); #1;
    $display("Count down at 00 with sat=0 -> q=%02h (wraps to FF!)", q);
    if (q !== 8'hFF) errors = errors + 1;
    sat = 1; up_down = 1; @(posedge clk); #1;
    $display("Count up at FF with sat=1   -> q=%02h (saturates at FF!)", q);
    if (q !== 8'hFF) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch3_Ex14: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
