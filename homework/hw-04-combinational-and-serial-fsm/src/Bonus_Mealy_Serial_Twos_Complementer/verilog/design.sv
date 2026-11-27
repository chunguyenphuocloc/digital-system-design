`timescale 1ns/1ps
// DSD Homework 4 - Bonus: Mealy serial two's complementer (LSB first)
// Student: Chu Nguyen Phuoc Loc
// z = x XOR q ; q_next = q OR x ; q = 0 in state A, q = 1 in state B ; rst -> A

// ---- cells_hw4.v : leaf flip-flops allowed in the structural models ----
module dff_r (input wire d, clk, rst, output reg q);   // async reset to 0
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule
module dff_s (input wire d, clk, rst, output reg q);   // async set to 1
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b1; else q <= d;
endmodule

// ---------------- Structural: one dff_r + XOR + OR ----------------
module tc_str (input wire clk, rst, x, output wire z);
  wire q, d;
  xor  g_z (z, x, q);                   // Mealy output
  or   g_d (d, x, q);                   // q_next = q + x
  dff_r f0 (d, clk, rst, q);
endmodule

// ---------------- Dataflow ----------------
module tc_df (input wire clk, rst, x, output wire z);
  reg  q;
  wire d;
  assign d = x | q;
  assign z = x ^ q;
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule

// ---------------- Behavioral: states A / B ----------------
module tc_beh (input wire clk, rst, x, output reg z);
  localparam A = 1'b0, B = 1'b1;
  reg state;
  always @(posedge clk or posedge rst) begin
    if (rst) state <= A;
    else if (state == A) state <= x ? B : A;   // first 1 seen -> invert from now on
    else                 state <= B;
  end
  always @(*) begin
    if (state == A) z = x;                     // copy
    else            z = ~x;                    // invert
  end
endmodule
