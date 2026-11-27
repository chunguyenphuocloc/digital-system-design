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
//  Example 29: 3-to-8 active-LOW decoder (decoder_3to8)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module decoder_3to8_gate (input [2:0] s, output [7:0] res);
  wire ns0, ns1, ns2;
  not n0 (ns0, s[0]);
  not n1 (ns1, s[1]);
  not n2 (ns2, s[2]);
  nand g0 (res[0], ns2, ns1, ns0);
  nand g1 (res[1], ns2, ns1, s[0]);
  nand g2 (res[2], ns2, s[1], ns0);
  nand g3 (res[3], ns2, s[1], s[0]);
  nand g4 (res[4], s[2], ns1, ns0);
  nand g5 (res[5], s[2], ns1, s[0]);
  nand g6 (res[6], s[2], s[1], ns0);
  nand g7 (res[7], s[2], s[1], s[0]);
endmodule

module decoder_3to8_dataflow (input [2:0] s, output [7:0] res);
  assign res = ~(8'b0000_0001 << s);
endmodule

module decoder_3to8_behav (input [2:0] s, output reg [7:0] res);
  always @(s) begin
    case (s)
      3'b000: res = 8'b1111_1110;
      3'b001: res = 8'b1111_1101;
      3'b010: res = 8'b1111_1011;
      3'b011: res = 8'b1111_0111;
      3'b100: res = 8'b1110_1111;
      3'b101: res = 8'b1101_1111;
      3'b110: res = 8'b1011_1111;
      default:res = 8'b0111_1111;
    endcase
  end
endmodule
