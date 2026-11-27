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
//  Example 20: 8-bit SISO shift register with clock enable (sreg_ce)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module sreg_ce_gate (input clk, input ce, input si, output so);
  wire [7:0] tmp, d_in;
  mux2_cell m0 (.d0(tmp[0]), .d1(si), .s(ce), .y(d_in[0]));
  dff_p     f0 (.clk(clk), .d(d_in[0]), .q(tmp[0]));
  genvar i;
  generate
    for (i = 1; i < 8; i = i + 1) begin : g_sr
      mux2_cell mi (.d0(tmp[i]), .d1(tmp[i-1]), .s(ce), .y(d_in[i]));
      dff_p     fi (.clk(clk), .d(d_in[i]), .q(tmp[i]));
    end
  endgenerate
  buf g_o (so, tmp[7]);
endmodule

module sreg_ce_dataflow (input clk, input ce, input si, output so);
  wire [7:0] tmp;
  wire [7:0] d_in = ce ? {tmp[6:0], si} : tmp;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : g_df
      dff_p fi (.clk(clk), .d(d_in[i]), .q(tmp[i]));
    end
  endgenerate
  assign so = tmp[7];
endmodule

module sreg_ce_behav (input clk, input ce, input si, output so);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk) begin
    if (ce) tmp <= {tmp[6:0], si};
  end
  assign so = tmp[7];
endmodule

module sreg_ce_behav_dbg (input clk, input ce, input si, output so, output [7:0] tmp_dbg);
  reg [7:0] tmp = 8'h00;
  always @(posedge clk) begin
    if (ce) tmp <= {tmp[6:0], si};
  end
  assign so = tmp[7];
  assign tmp_dbg = tmp;
endmodule
