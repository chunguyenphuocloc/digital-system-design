`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 1 (Ex. 1): Synchronous Reset D-FF (d & ~r)
module dff_p (input clk, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk) q <= d;
endmodule

module dff_sreset_gate (input d, input clk, input r, output q);
  wire nr, d_in;
  not   g0 (nr, r);
  and   g1 (d_in, d, nr);
  dff_p u0 (.clk(clk), .d(d_in), .q(q));
endmodule

module dff_sreset_dataflow (input d, input clk, input r, output q);
  wire d_in = r ? 1'b0 : d;
  dff_p u0 (.clk(clk), .d(d_in), .q(q));
endmodule

module dff_sreset_behav (input d, input clk, input r, output reg q);
  initial q = 1'b0;
  always @(posedge clk) begin
    if (r) q <= 1'b0;
    else   q <= d;
  end
endmodule

module tb;
  reg d, clk, r;
  wire q_g, q_d, q_b;
  integer errors = 0;
  dff_sreset_gate     u_g (.d(d), .clk(clk), .r(r), .q(q_g));
  dff_sreset_dataflow u_d (.d(d), .clk(clk), .r(r), .q(q_d));
  dff_sreset_behav    u_b (.d(d), .clk(clk), .r(r), .q(q_b));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch1 Ex01: DFF with Synchronous Reset (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    r = 0; d = 1; @(posedge clk); #1;
    $display("t=%0t | r=%b d=%b -> q_gate=%b q_df=%b q_bh=%b", $time, r, d, q_g, q_d, q_b);
    if (q_g !== 1 || q_d !== 1 || q_b !== 1) errors = errors + 1;
    r = 1; d = 1; @(posedge clk); #1;
    $display("t=%0t | r=%b d=%b -> q_gate=%b q_df=%b q_bh=%b (sync reset active)", $time, r, d, q_g, q_d, q_b);
    if (q_g !== 0 || q_d !== 0 || q_b !== 0) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch1_Ex01: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
