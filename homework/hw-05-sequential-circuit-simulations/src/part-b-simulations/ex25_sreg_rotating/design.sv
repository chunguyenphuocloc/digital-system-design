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
//  Example 25: 8-bit Johnson (twisted-ring) counter (sreg_rotating)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module sreg_rotating_gate (input clk, input s, output [7:0] q);
  wire [7:0] d_in;
  wire inv_msb;
  not g_inv (inv_msb, q[7]);
  or  g0    (d_in[0], inv_msb, s);
  dff_p f0  (.clk(clk), .d(d_in[0]), .q(q[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_jc
      or    gi (d_in[i], q[i-1], s);
      dff_p fi (.clk(clk), .d(d_in[i]), .q(q[i]));
    end
  endgenerate
endmodule

module sreg_rotating_dataflow (input clk, input s, output [7:0] q);
  wire [7:0] d_in = s ? 8'hFF : {q[6:0], ~q[7]};
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_df
      dff_p fi (.clk(clk), .d(d_in[i]), .q(q[i]));
    end
  endgenerate
endmodule

module sreg_rotating_behav (input clk, input s, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) begin
    if (s) q <= 8'hFF;
    else   q <= {q[6:0], ~q[7]};
  end
endmodule
