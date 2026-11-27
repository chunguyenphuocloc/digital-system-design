`timescale 1ns/1ns
// =============================================================================
//  dsd_cells.v — Gate & Flip-Flop Primitive Cell Library for DSD Homework 5
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`ifndef DSD_CELLS_V
`define DSD_CELLS_V

// Positive-edge D flip-flop
module dff_p (input clk, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk) q <= d;
endmodule

// Negative-edge D flip-flop
module dff_n (input clk, input d, output reg q);
  initial q = 1'b0;
  always @(negedge clk) q <= d;
endmodule

// Positive-edge D flip-flop with active-high asynchronous clear
module dff_pc (input clk, input clr, input d, output reg q);
  initial q = 1'b0;
  always @(posedge clk or posedge clr)
    if (clr) q <= 1'b0;
    else     q <= d;
endmodule

// Positive-edge D flip-flop with active-high asynchronous preset
module dff_ps (input clk, input pre, input d, output reg q);
  initial q = 1'b1;
  always @(posedge clk or posedge pre)
    if (pre) q <= 1'b1;
    else     q <= d;
endmodule

// Active-high transparent D latch
module dlatch_p (input g, input d, output reg q);
  initial q = 1'b0;
  always @(g or d)
    if (g) q <= d;
endmodule

// 1-bit 2-to-1 multiplexer cell (gate-level building block)
module mux2_cell (input d0, input d1, input s, output y);
  wire ns, a0, a1;
  not g0 (ns, s);
  and g1 (a0, d0, ns);
  and g2 (a1, d1, s);
  or  g3 (y, a0, a1);
endmodule

// 1-bit Full Adder cell (gate-level building block)
module fa_cell (input a, input b, input ci, output sum, output co);
  wire axb, ab, axb_ci;
  xor g0 (axb, a, b);
  xor g1 (sum, axb, ci);
  and g2 (ab, a, b);
  and g3 (axb_ci, axb, ci);
  or  g4 (co, ab, axb_ci);
endmodule

`endif

// =============================================================================
//  Example 43: 3-stage pipelined unsigned 8x4 multiplier (mult_pipe_u8x4)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================

// --- Base cells from Example 39 ---

module mult_u8x4_gate (input [7:0] a, input [3:0] b, output [11:0] res);
  wire [7:0] pp0, pp1, pp2, pp3;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_pp
      and a0 (pp0[i], a[i], b[0]);
      and a1 (pp1[i], a[i], b[1]);
      and a2 (pp2[i], a[i], b[2]);
      and a3 (pp3[i], a[i], b[3]);
    end
  endgenerate
  assign res = {4'b0, pp0} + ({3'b0, pp1, 1'b0}) + ({2'b0, pp2, 2'b0}) + ({1'b0, pp3, 3'b0});
endmodule

module mult_u8x4_dataflow (input [7:0] a, input [3:0] b, output [11:0] res);
  assign res = a * b;
endmodule

module mult_u8x4_behav (input [7:0] a, input [3:0] b, output reg [11:0] res);
  always @(a or b) begin
    res = a * b;
  end
endmodule

module mult_pipe_u8x4_gate (input clk, input [7:0] a, input [3:0] b, output [11:0] res);
  wire [11:0] p0, s1, s2;
  mult_u8x4_gate u_m (.a(a), .b(b), .res(p0));
  genvar i;
  generate
    for (i = 0; i < 12; i = i + 1) begin : g_pipe
      dff_p f1 (.clk(clk), .d(p0[i]), .q(s1[i]));
      dff_p f2 (.clk(clk), .d(s1[i]), .q(s2[i]));
      dff_p f3 (.clk(clk), .d(s2[i]), .q(res[i]));
    end
  endgenerate
endmodule

module mult_pipe_u8x4_dataflow (input clk, input [7:0] a, input [3:0] b, output [11:0] res);
  wire [11:0] p0 = a * b;
  wire [11:0] s1, s2;
  genvar i;
  generate
    for (i = 0; i < 12; i = i + 1) begin : g_df
      dff_p f1 (.clk(clk), .d(p0[i]), .q(s1[i]));
      dff_p f2 (.clk(clk), .d(s1[i]), .q(s2[i]));
      dff_p f3 (.clk(clk), .d(s2[i]), .q(res[i]));
    end
  endgenerate
endmodule

module mult_pipe_u8x4_behav (input clk, input [7:0] a, input [3:0] b, output reg [11:0] res);
  reg [11:0] s1 = 12'h000, s2 = 12'h000;
  initial res = 12'h000;
  always @(posedge clk) begin
    s1  <= a * b;
    s2  <= s1;
    res <= s2;
  end
endmodule
