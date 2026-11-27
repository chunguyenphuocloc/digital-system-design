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
//  Example 52: Single-port Block RAM 32x4 with enable (ram_sync_en)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================

// --- Base cells from Example 46 ---

module ram_rf_gate (input clk, input en, input we, input [4:0] addr, input [3:0] di, output [3:0] dout);
  reg [3:0] RAM [0:31];
  reg [3:0] do_r = 4'h0;
  integer k;
  initial for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  always @(posedge clk) begin
    if (en) begin
      if (we) RAM[addr] <= di;
      do_r <= RAM[addr];
    end
  end
  buf b0(dout[0], do_r[0]); buf b1(dout[1], do_r[1]);
  buf b2(dout[2], do_r[2]); buf b3(dout[3], do_r[3]);
endmodule

module ram_rf_dataflow (input clk, input en, input we, input [4:0] addr, input [3:0] di, output [3:0] dout);
  reg [3:0] RAM [0:31];
  reg [3:0] do_r = 4'h0;
  integer k;
  initial for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  always @(posedge clk) begin
    if (en) begin
      if (we) RAM[addr] <= di;
      do_r <= RAM[addr];
    end
  end
  assign dout = do_r;
endmodule

module ram_rf_behav (input clk, input en, input we, input [4:0] addr, input [3:0] di, output reg [3:0] dout);
  reg [3:0] RAM [0:31];
  integer k;
  initial begin
    dout = 4'h0;
    for (k = 0; k < 32; k = k + 1) RAM[k] = 4'h0;
  end
  always @(posedge clk) begin
    if (en) begin
      if (we) RAM[addr] <= di;
      dout <= RAM[addr];
    end
  end
endmodule

module ram_sync_en_gate (input clk, input en, input we, input [4:0] addr, input [3:0] di, output [3:0] dout);
  ram_rf_gate u0 (.clk(clk), .en(en), .we(we), .addr(addr), .di(di), .dout(dout));
endmodule

module ram_sync_en_dataflow (input clk, input en, input we, input [4:0] addr, input [3:0] di, output [3:0] dout);
  ram_rf_dataflow u0 (.clk(clk), .en(en), .we(we), .addr(addr), .di(di), .dout(dout));
endmodule

module ram_sync_en_behav (input clk, input en, input we, input [4:0] addr, input [3:0] di, output [3:0] dout);
  ram_rf_behav u0 (.clk(clk), .en(en), .we(we), .addr(addr), .di(di), .dout(dout));
endmodule
