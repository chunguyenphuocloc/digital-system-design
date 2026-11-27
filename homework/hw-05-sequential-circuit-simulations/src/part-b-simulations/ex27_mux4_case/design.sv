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
//  Example 27: 4-to-1 multiplexer (case statement) (mux4_case)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module mux4_case_gate (input a, input b, input c, input d, input [1:0] s, output o);
  wire ns0, ns1, y0, y1, y2, y3;
  not g0 (ns0, s[0]);
  not g1 (ns1, s[1]);
  and a0 (y0, a, ns1, ns0);
  and a1 (y1, b, ns1, s[0]);
  and a2 (y2, c, s[1], ns0);
  and a3 (y3, d, s[1], s[0]);
  or  g_o(o, y0, y1, y2, y3);
endmodule

module mux4_case_dataflow (input a, input b, input c, input d, input [1:0] s, output o);
  assign o = (~s[1] & ~s[0] & a) |
             (~s[1] &  s[0] & b) |
             ( s[1] & ~s[0] & c) |
             ( s[1] &  s[0] & d);
endmodule

module mux4_case_behav (input a, input b, input c, input d, input [1:0] s, output reg o);
  always @(a or b or c or d or s) begin
    case (s)
      2'b00:   o = a;
      2'b01:   o = b;
      2'b10:   o = c;
      default: o = d;
    endcase
  end
endmodule
