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
//  Example 37: 8-bit signed adder with carry-in and sign extension (adder_s8_cico)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module adder_s8_cico_gate (input signed [7:0] a, input signed [7:0] b, input ci,
                           output signed [7:0] sum, output co);
  wire [8:0] c;
  wire s8;
  fa_cell fa0 (.a(a[0]), .b(b[0]), .ci(ci), .sum(sum[0]), .co(c[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_rca
      fa_cell fai (.a(a[i]), .b(b[i]), .ci(c[i-1]), .sum(sum[i]), .co(c[i]));
    end
  endgenerate
  fa_cell fa8 (.a(a[7]), .b(b[7]), .ci(c[7]), .sum(s8), .co(c[8]));
  buf g_co (co, s8);
endmodule

module adder_s8_cico_dataflow (input signed [7:0] a, input signed [7:0] b, input ci,
                               output signed [7:0] sum, output co);
  assign {co, sum} = {a[7], a} + {b[7], b} + ci;
endmodule

module adder_s8_cico_behav (input signed [7:0] a, input signed [7:0] b, input ci,
                            output reg signed [7:0] sum, output reg co);
  reg signed [8:0] tmp;
  always @(a or b or ci) begin
    tmp = {a[7], a} + {b[7], b} + $signed({1'b0, ci});
    sum = tmp[7:0];
    co  = tmp[8];
  end
endmodule
