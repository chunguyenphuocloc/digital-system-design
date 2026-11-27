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
//  Example 19: 32-bit serial-in serial-out shift register (sreg_32bit)
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
module sreg_32bit_gate (input clk, input si, output so);
  wire [31:0] tmp;
  dff_p f0 (.clk(clk), .d(si), .q(tmp[0]));
  genvar i;
  generate
    for (i = 1; i < 32; i = i + 1) begin : g_sr
      dff_p fi (.clk(clk), .d(tmp[i-1]), .q(tmp[i]));
    end
  endgenerate
  buf g_o (so, tmp[31]);
endmodule

module sreg_32bit_dataflow (input clk, input si, output so);
  wire [31:0] tmp;
  wire [31:0] next_tmp = {tmp[30:0], si};
  genvar i;
  generate
    for (i = 0; i < 32; i = i + 1) begin : g_df
      dff_p fi (.clk(clk), .d(next_tmp[i]), .q(tmp[i]));
    end
  endgenerate
  assign so = tmp[31];
endmodule

module sreg_32bit_behav (input clk, input si, output so);
  reg [31:0] tmp = 32'h0000_0000;
  always @(posedge clk) begin
    tmp <= {tmp[30:0], si};
  end
  assign so = tmp[31];
endmodule

module sreg_32bit_behav_dbg (input clk, input si, output so, output [31:0] tmp_dbg);
  reg [31:0] tmp = 32'h0000_0000;
  always @(posedge clk) begin
    tmp <= {tmp[30:0], si};
  end
  assign so = tmp[31];
  assign tmp_dbg = tmp;
endmodule
