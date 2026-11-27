// ============================================================================
// Digital Signal Design - Lecture 7: Verilog Programming Tutorial
// Chapter 1: Flip-flops, registers and latches
// Example 1: D Flip-Flop with Synchronous Set (Slide 15 - 17)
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
    #3 q <= d; // ~3 ns propagation delay (slide 17)
  end
endmodule

// ----------------------------------------------------------------------------
// Model 1: Gate-level / Structural (Slide 16)
// ----------------------------------------------------------------------------
module flop_ss_gate (
    input clk,
    input d,
    input s,
    output q
);
  wire dnext;
  or  g_or (dnext, s, d);
  dff_gate u_ff (
      .clk(clk),
      .d(dnext),
      .q(q)
  );
endmodule

// ----------------------------------------------------------------------------
// Model 2: Data-flow (Slide 16)
// Master/slave latch pair representation
// ----------------------------------------------------------------------------
module flop_ss_dataflow (
    input clk,
    input d,
    input s,
    output q
);
  wire dnext, m;
  // next-state equation
  assign dnext = s | d;
  assign m = ~clk ? dnext : m;
  assign q =  clk ? m     : q;
endmodule

// ----------------------------------------------------------------------------
// Model 3: Behavioral (Course template - Slide 16)
// ----------------------------------------------------------------------------
module flop_ss_behav (
    input clk,
    input d,
    input s,
    output reg q
);
  always @(posedge clk)
  begin
    if (s)
      q <= 1'b1;
    else
      q <= d;
  end
endmodule
