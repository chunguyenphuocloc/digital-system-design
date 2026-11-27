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
//  Example 32: 8-bit logical left barrel shifter (0..3 bits) (lshift_8bit)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module lshift_8bit_gate (input [7:0] di, input [1:0] sel, output [7:0] so);
  wire [7:0] s1;
  mux2_cell m1_0 (.d0(di[0]), .d1(1'b0),  .s(sel[0]), .y(s1[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_st1
      mux2_cell m1_i (.d0(di[i]), .d1(di[i-1]), .s(sel[0]), .y(s1[i]));
    end
  endgenerate
  mux2_cell m2_0 (.d0(s1[0]), .d1(1'b0),  .s(sel[1]), .y(so[0]));
  mux2_cell m2_1 (.d0(s1[1]), .d1(1'b0),  .s(sel[1]), .y(so[1]));
  generate
    for (i = 2; i < 8; i = i + 1) begin : g_st2
      mux2_cell m2_i (.d0(s1[i]), .d1(s1[i-2]), .s(sel[1]), .y(so[i]));
    end
  endgenerate
endmodule

module lshift_8bit_dataflow (input [7:0] di, input [1:0] sel, output [7:0] so);
  assign so = di << sel;
endmodule

module lshift_8bit_behav (input [7:0] di, input [1:0] sel, output reg [7:0] so);
  always @(di or sel) begin
    case (sel)
      2'b00:   so = di;
      2'b01:   so = {di[6:0], 1'b0};
      2'b10:   so = {di[5:0], 2'b00};
      default: so = {di[4:0], 3'b000};
    endcase
  end
endmodule
