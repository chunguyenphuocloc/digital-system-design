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
//  Example 24: 8-bit parallel-in serial-out (PISO) shift register (sreg_piso)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module sreg_piso_gate (input clk, input aload, input [7:0] d, output so);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) tmp <= d;
    else       tmp <= {tmp[6:0], 1'b0};
  end
  buf g_o (so, tmp[7]);
endmodule

module sreg_piso_dataflow (input clk, input aload, input [7:0] d, output so);
  reg [7:0] tmp = 8'h00;
  wire [7:0] next_tmp = {tmp[6:0], 1'b0};
  always @(posedge clk or posedge aload) begin
    if (aload) tmp <= d;
    else       tmp <= next_tmp;
  end
  assign so = tmp[7];
endmodule

module sreg_piso_behav (input clk, input aload, input [7:0] d, output so);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) tmp <= d;
    else       tmp <= {tmp[6:0], 1'b0};
  end
  assign so = tmp[7];
endmodule

module sreg_piso_behav_dbg (input clk, input aload, input [7:0] d, output so, output [7:0] tmp_dbg);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) tmp <= d;
    else       tmp <= {tmp[6:0], 1'b0};
  end
  assign so = tmp[7];
  assign tmp_dbg = tmp;
endmodule
