`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 1 (Ex. 3+4): D-FF with Both Async Clear (priority) and Async Preset
module dff_aclr_apre (input d, input clk, input clr, input pre, output reg q);
  initial q = 1'b0;
  always @(posedge clk or posedge clr or posedge pre) begin
    if (clr)      q <= 1'b0;
    else if (pre) q <= 1'b1;
    else          q <= d;
  end
endmodule

module tb;
  reg d, clk, clr, pre;
  wire q;
  integer errors = 0;
  dff_aclr_apre dut (.d(d), .clk(clk), .clr(clr), .pre(pre), .q(q));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch1 Ex03+04: Combined Async Clear & Preset (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    clr = 0; pre = 1; d = 0; #5;
    $display("t=%0t | clr=%b pre=%b -> q=%b (preset to 1)", $time, clr, pre, q);
    if (q !== 1'b1) errors = errors + 1;
    clr = 1; pre = 1; #5;
    $display("t=%0t | clr=%b pre=%b -> q=%b (both=1: clr dominates -> 0)", $time, clr, pre, q);
    if (q !== 1'b0) errors = errors + 1;
    clr = 0; pre = 0; d = 1; @(posedge clk); #1;
    $display("t=%0t | clr=%b pre=%b d=%b -> q=%b (clocked load)", $time, clr, pre, d, q);
    if (q !== 1'b1) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch1_Ex03_04: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
