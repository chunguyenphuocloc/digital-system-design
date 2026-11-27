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
//  Example 53: Dual-port RAM 32x4 (single clock, sync read) (dpram_oneclk)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module dpram_oneclk_gate (input clk, input we, input [4:0] a, input [4:0] dpra,
                          input [3:0] di, output [3:0] spo, output [3:0] dpo);
  reg [3:0] RAM [0:31];
  reg [3:0] spo_r = 4'h0, dpo_r = 4'h0;
  integer k;
  initial for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  always @(posedge clk) begin
    if (we) RAM[a] <= di;
    spo_r <= RAM[a];
    dpo_r <= RAM[dpra];
  end
  assign spo = spo_r;
  assign dpo = dpo_r;
endmodule

module dpram_oneclk_dataflow (input clk, input we, input [4:0] a, input [4:0] dpra,
                              input [3:0] di, output [3:0] spo, output [3:0] dpo);
  dpram_oneclk_gate u0 (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di), .spo(spo), .dpo(dpo));
endmodule

module dpram_oneclk_behav (input clk, input we, input [4:0] a, input [4:0] dpra,
                           input [3:0] di, output reg [3:0] spo, output reg [3:0] dpo);
  reg [3:0] RAM [0:31];
  integer k;
  initial begin
    spo = 4'h0; dpo = 4'h0;
    for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  end
  always @(posedge clk) begin
    if (we) RAM[a] <= di;
    spo <= RAM[a];
    dpo <= RAM[dpra];
  end
endmodule
