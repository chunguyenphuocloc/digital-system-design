`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 6 (Ex. 39 vs 40 vs 43): 0-, 1-, and 3-Cycle Multiplier Latency Comparison
module mult_comb (input [7:0] a, input [3:0] b, output [11:0] res);
  assign res = a * b;
endmodule

module mult_reg1 (input clk, input [7:0] a, input [3:0] b, output reg [11:0] res);
  initial res = 12'h000;
  always @(posedge clk) res <= a * b;
endmodule

module mult_pipe3 (input clk, input [7:0] a, input [3:0] b, output reg [11:0] res);
  reg [11:0] s1 = 0, s2 = 0;
  initial res = 12'h000;
  always @(posedge clk) begin
    s1  <= a * b;
    s2  <= s1;
    res <= s2;
  end
endmodule

module tb;
  reg clk; reg [7:0] a; reg [3:0] b;
  wire [11:0] r_comb, r_reg1, r_pipe3;
  integer cyc, errors = 0;
  mult_comb  u39 (.a(a), .b(b), .res(r_comb));
  mult_reg1  u40 (.clk(clk), .a(a), .b(b), .res(r_reg1));
  mult_pipe3 u43 (.clk(clk), .a(a), .b(b), .res(r_pipe3));
  initial clk = 0; always #10 clk = ~clk;
  initial begin
    $display("=== Part D Ch6 Ex39/40/43: Multiplier Latency Comparison (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    a = 8'd29; b = 4'd3; // product = 87 (0x057)
    #1; $display("Cycle 0 (before clk) | comb=%03h reg1=%03h pipe3=%03h", r_comb, r_reg1, r_pipe3);
    for (cyc = 1; cyc <= 4; cyc = cyc + 1) begin
      @(posedge clk); #1;
      $display("Cycle %0d (after clk)  | comb=%03h reg1=%03h pipe3=%03h", cyc, r_comb, r_reg1, r_pipe3);
      if (cyc == 1) begin a = 8'd10; b = 4'd2; end
    end
    if (r_pipe3 !== 12'd20) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch6_Ex39_40_43: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
