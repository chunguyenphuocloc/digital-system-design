// ============================================================================
// Digital Signal Design - Lecture 7: Verilog Programming Tutorial
// Chapter 1: Flip-flops, registers and latches
// Example 3: 4-bit Register with Async Set and Clock Enable (Slide 21 - 23)
// ============================================================================

`timescale 1ns/1ps

// ----------------------------------------------------------------------------
// Gate-level Cell Primitives (dsd_cells.v)
// ----------------------------------------------------------------------------
module mux2_gate (
    input  a,
    input  b,
    input  s,
    output y
);
  assign #1 y = s ? b : a;
endmodule

module dff_s_gate (
    input      clk,
    input      d,
    input      set,
    output reg q
);
  initial q = 1'b0;
  always @(posedge clk or posedge set) begin
    if (set)
      #2 q <= 1'b1;   // async set: immediate effect (~2ns gate delay)
    else
      #3 q <= d;      // clocked loading (~3ns gate delay)
  end
endmodule

// ----------------------------------------------------------------------------
// Model 1: Gate-level / Structural (Slide 22)
// ----------------------------------------------------------------------------
module reg4_aset_ce_gate (
    input            clk,
    input      [3:0] d,
    input            ce,
    input            pre,
    output     [3:0] q
);
  wire [3:0] dnext;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : slice
      mux2_gate  u_mux (.a(q[i]), .b(d[i]), .s(ce), .y(dnext[i]));
      dff_s_gate u_ff  (.clk(clk), .d(dnext[i]), .set(pre), .q(q[i]));
    end
  endgenerate
endmodule

// ----------------------------------------------------------------------------
// Model 2: Data-flow (Slide 22)
// ----------------------------------------------------------------------------
module reg4_aset_ce_dataflow (
    input        clk,
    input  [3:0] d,
    input        ce,
    input        pre,
    output [3:0] q
);
  wire [3:0] dnext, m;
  // enable mux
  assign dnext = ce ? d : q;
  assign m     = pre ? 4'b1111 : (~clk ? dnext : m);
  assign q     = pre ? 4'b1111 : ( clk ? m     : q);
endmodule

// ----------------------------------------------------------------------------
// Model 3: Behavioral (Course template - Slide 22)
// ----------------------------------------------------------------------------
module reg4_aset_ce_behav (
    input            clk,
    input      [3:0] d,
    input            ce,
    input            pre,
    output reg [3:0] q
);
  always @(posedge clk or posedge pre)
  begin
    if (pre)
      q <= 4'b1111;
    else if (ce)
      q <= d;
  end
endmodule
