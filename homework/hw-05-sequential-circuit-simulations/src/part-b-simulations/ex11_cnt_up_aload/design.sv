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
//  Example 11: 8-bit up counter with asynchronous parallel load (cnt_up_aload)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module cnt_up_aload_gate (input clk, input aload, input [7:0] d, output reg [7:0] q);
  wire [7:0] inc, co;
  fa_cell fa0 (.a(q[0]), .b(1'b1), .ci(1'b0), .sum(inc[0]), .co(co[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_inc
      fa_cell fai (.a(q[i]), .b(1'b0), .ci(co[i-1]), .sum(inc[i]), .co(co[i]));
    end
  endgenerate
  initial q = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) q <= d;
    else       q <= inc;
  end
endmodule

module cnt_up_aload_dataflow (input clk, input aload, input [7:0] d, output reg [7:0] q);
  wire [7:0] q_next = q + 8'd1;
  initial q = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) q <= d;
    else       q <= q_next;
  end
endmodule

module cnt_up_aload_behav (input clk, input aload, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk or posedge aload) begin
    if (aload) q <= d;
    else       q <= q + 8'd1;
  end
endmodule
