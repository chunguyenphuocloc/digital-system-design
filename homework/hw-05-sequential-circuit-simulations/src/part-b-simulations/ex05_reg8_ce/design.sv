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
//  Example 05: 8-bit register with clock enable (reg8_ce)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module reg8_ce_gate (input [7:0] d, input clk, input ce, input clr, output [7:0] q);
  wire [7:0] d_in;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_bit
      mux2_cell m_i (.d0(q[i]), .d1(d[i]), .s(ce), .y(d_in[i]));
      dff_pc    f_i (.clk(clk), .clr(clr), .d(d_in[i]), .q(q[i]));
    end
  endgenerate
endmodule

module reg8_ce_dataflow (input [7:0] d, input clk, input ce, input clr, output [7:0] q);
  wire [7:0] d_in = ce ? d : q;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_df
      dff_pc f_i (.clk(clk), .clr(clr), .d(d_in[i]), .q(q[i]));
    end
  endgenerate
endmodule

module reg8_ce_behav (input [7:0] d, input clk, input ce, input clr, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk or posedge clr) begin
    if (clr)     q <= 8'h00;
    else if (ce) q <= d;
  end
endmodule
