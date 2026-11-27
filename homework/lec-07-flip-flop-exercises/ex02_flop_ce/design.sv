// ============================================================================
// Digital Signal Design - Lecture 7: Verilog Programming Tutorial
// Chapter 1: Flip-flops, registers and latches
// Example 2: D Flip-Flop with Clock Enable (Slide 18 - 20)
// ============================================================================

`timescale 1ns/1ps

// ----------------------------------------------------------------------------
// Gate-level Cell Primitive: D flip-flop (dsd_cells.v)
// Positive edge-triggered D flip-flop with gate delay (~2-3 ns)
// ----------------------------------------------------------------------------
module dff_gate (
    input clk,
    input d,
    output reg q
);
  initial q = 1'b0;
  always @(posedge clk) begin
    #3 q <= d; // ~3 ns propagation delay (slide 17 & 20)
  end
endmodule

// ----------------------------------------------------------------------------
// Model 1: Gate-level / Structural (Slide 19)
// ----------------------------------------------------------------------------
module flop_ce_gate (
    input clk,
    input d,
    input ce,
    output q
);
  wire ce_n, t_new, t_old, dnext;
  not g_n  (ce_n, ce);
  // take new data when ce = 1
  and g_a1 (t_new, ce,   d);
  // keep old value when ce = 0
  and g_a2 (t_old, ce_n, q);
  // D = ce·d + ce'·q
  or  g_o  (dnext, t_new, t_old);
  dff_gate u_ff (
      .clk(clk),
      .d(dnext),
      .q(q)
  );
endmodule

// ----------------------------------------------------------------------------
// Model 2: Data-flow (Slide 19)
// ----------------------------------------------------------------------------
module flop_ce_dataflow (
    input clk,
    input d,
    input ce,
    output q
);
  wire dnext, m;
  assign dnext = (ce & d) | (~ce & q);
  // master latch
  assign m = ~clk ? dnext : m;
  // slave latch
  assign q =  clk ? m     : q;
endmodule

// ----------------------------------------------------------------------------
// Model 3: Behavioral (Course template - Slide 19)
// ----------------------------------------------------------------------------
module flop_ce_behav (
    input clk,
    input d,
    input ce,
    output reg q
);
  always @(posedge clk)
  begin
    if (ce)
      q <= d;
  end
endmodule
