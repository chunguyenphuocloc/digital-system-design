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
//  Example 45: Resource sharing: MUX + single 8-bit adder (res_sharing)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================

// --- Base cells from Example 33 ---

module adder_u8_gate (input [7:0] a, input [7:0] b, output [7:0] sum);
  wire [7:0] co;
  fa_cell fa0 (.a(a[0]), .b(b[0]), .ci(1'b0), .sum(sum[0]), .co(co[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_rca
      fa_cell fai (.a(a[i]), .b(b[i]), .ci(co[i-1]), .sum(sum[i]), .co(co[i]));
    end
  endgenerate
endmodule

module adder_u8_dataflow (input [7:0] a, input [7:0] b, output [7:0] sum);
  assign sum = a + b;
endmodule

module adder_u8_behav (input [7:0] a, input [7:0] b, output reg [7:0] sum);
  always @(a or b) begin
    sum = a + b;
  end
endmodule

module res_sharing_gate (input [7:0] a, input [7:0] b, input [7:0] c, input oper, output [7:0] res);
  wire [7:0] op_b;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_mux
      mux2_cell mi (.d0(c[i]), .d1(b[i]), .s(oper), .y(op_b[i]));
    end
  endgenerate
  adder_u8_gate u_add (.a(a), .b(op_b), .sum(res));
endmodule

module res_sharing_dataflow (input [7:0] a, input [7:0] b, input [7:0] c, input oper, output [7:0] res);
  wire [7:0] op_b = oper ? b : c;
  assign res = a + op_b;
endmodule

module res_sharing_behav (input [7:0] a, input [7:0] b, input [7:0] c, input oper, output reg [7:0] res);
  always @(a or b or c or oper) begin
    if (oper) res = a + b;
    else      res = a + c;
  end
endmodule
