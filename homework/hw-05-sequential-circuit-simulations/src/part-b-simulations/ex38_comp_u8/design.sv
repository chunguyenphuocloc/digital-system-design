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
//  Example 38: 8-bit unsigned magnitude comparator (a >= b) (comp_u8)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module comp_u8_gate (input [7:0] a, input [7:0] b, output cmp);
  wire [7:0] nb, diff, c;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_inv
      not ni (nb[i], b[i]);
    end
  endgenerate
  fa_cell fa0 (.a(a[0]), .b(nb[0]), .ci(1'b1), .sum(diff[0]), .co(c[0]));
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_sub
      fa_cell fai (.a(a[i]), .b(nb[i]), .ci(c[i-1]), .sum(diff[i]), .co(c[i]));
    end
  endgenerate
  buf g_cmp (cmp, c[7]);
endmodule

module comp_u8_dataflow (input [7:0] a, input [7:0] b, output cmp);
  assign cmp = (a >= b);
endmodule

module comp_u8_behav (input [7:0] a, input [7:0] b, output reg cmp);
  always @(a or b) begin
    if (a >= b) cmp = 1'b1;
    else        cmp = 1'b0;
  end
endmodule
