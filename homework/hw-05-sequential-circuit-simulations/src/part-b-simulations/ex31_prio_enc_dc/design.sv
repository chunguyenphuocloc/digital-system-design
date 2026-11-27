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
//  Example 31: 8-to-3 priority encoder (casez don't-care) (prio_enc_dc)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================

// --- Base cells from Example 30 ---

module prio_enc_if_gate (input [7:0] sel, output [2:0] code);
  wire [2:0] c6 = sel[6] ? 3'b110 : 3'b111;
  wire [2:0] c5 = sel[5] ? 3'b101 : c6;
  wire [2:0] c4 = sel[4] ? 3'b100 : c5;
  wire [2:0] c3 = sel[3] ? 3'b011 : c4;
  wire [2:0] c2 = sel[2] ? 3'b010 : c3;
  wire [2:0] c1 = sel[1] ? 3'b001 : c2;
  mux2_cell m0 (.d0(c1[0]), .d1(1'b0), .s(sel[0]), .y(code[0]));
  mux2_cell m1 (.d0(c1[1]), .d1(1'b0), .s(sel[0]), .y(code[1]));
  mux2_cell m2 (.d0(c1[2]), .d1(1'b0), .s(sel[0]), .y(code[2]));
endmodule

module prio_enc_if_dataflow (input [7:0] sel, output [2:0] code);
  assign code = sel[0] ? 3'b000 :
                sel[1] ? 3'b001 :
                sel[2] ? 3'b010 :
                sel[3] ? 3'b011 :
                sel[4] ? 3'b100 :
                sel[5] ? 3'b101 :
                sel[6] ? 3'b110 : 3'b111;
endmodule

module prio_enc_if_behav (input [7:0] sel, output reg [2:0] code);
  always @(sel) begin
    if      (sel[0]) code = 3'b000;
    else if (sel[1]) code = 3'b001;
    else if (sel[2]) code = 3'b010;
    else if (sel[3]) code = 3'b011;
    else if (sel[4]) code = 3'b100;
    else if (sel[5]) code = 3'b101;
    else if (sel[6]) code = 3'b110;
    else             code = 3'b111;
  end
endmodule

module prio_enc_dc_gate (input [7:0] sel, output [2:0] code);
  prio_enc_if_gate u0 (.sel(sel), .code(code));
endmodule

module prio_enc_dc_dataflow (input [7:0] sel, output [2:0] code);
  prio_enc_if_dataflow u0 (.sel(sel), .code(code));
endmodule

module prio_enc_dc_behav (input [7:0] sel, output reg [2:0] code);
  always @(sel) begin
    casez (sel)
      8'bzzzz_zzz1: code = 3'b000;
      8'bzzzz_zz10: code = 3'b001;
      8'bzzzz_z100: code = 3'b010;
      8'bzzzz_1000: code = 3'b011;
      8'bzzz1_0000: code = 3'b100;
      8'bzz10_0000: code = 3'b101;
      8'bz100_0000: code = 3'b110;
      default:      code = 3'b111;
    endcase
  end
endmodule
