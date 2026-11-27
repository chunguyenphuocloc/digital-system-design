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
//  Example 26: 4-to-1 multiplexer (if-else) (mux4_if)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module mux4_if_gate (input a, input b, input c, input d, input [1:0] s, output o);
  wire w0, w1;
  mux2_cell m0 (.d0(a), .d1(b), .s(s[0]), .y(w0));
  mux2_cell m1 (.d0(c), .d1(d), .s(s[0]), .y(w1));
  mux2_cell m2 (.d0(w0), .d1(w1), .s(s[1]), .y(o));
endmodule

module mux4_if_dataflow (input a, input b, input c, input d, input [1:0] s, output o);
  assign o = (s == 2'b00) ? a :
             (s == 2'b01) ? b :
             (s == 2'b10) ? c : d;
endmodule

module mux4_if_behav (input a, input b, input c, input d, input [1:0] s, output reg o);
  always @(a or b or c or d or s) begin
    if      (s == 2'b00) o = a;
    else if (s == 2'b01) o = b;
    else if (s == 2'b10) o = c;
    else                 o = d;
  end
endmodule
