`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 1 (Ex. 6): Fix Unintended Latch by Completing Else Branch vs Registered Output
module comb_no_latch (input g, input d, output reg q);
  always @(*) begin
    if (g) q = d;
    else   q = 1'b0; // Complete else branch -> purely combinational AND gate (no latch!)
  end
endmodule

module reg_sync_en (input clk, input g, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk) begin
    if (g) q <= d;   // Edge-triggered FF with clock-enable holds old value safely
  end
endmodule

module tb;
  reg clk, g, d; wire q_comb, q_reg; integer errors = 0;
  comb_no_latch u_c (.g(g), .d(d), .q(q_comb));
  reg_sync_en   u_r (.clk(clk), .g(g), .d(d), .q(q_reg));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch1 Ex06: Fix Unintended Latch (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    g = 1; d = 1; @(posedge clk); #1;
    $display("t=%0t | g=%b d=%b | q_comb=%b q_reg=%b", $time, g, d, q_comb, q_reg);
    g = 0; d = 1; @(posedge clk); #1;
    $display("t=%0t | g=%b d=%b | q_comb=%b (returns to 0) q_reg=%b (holds 1)", $time, g, d, q_comb, q_reg);
    if (q_comb !== 1'b0 || q_reg !== 1'b1) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch1_Ex06: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
