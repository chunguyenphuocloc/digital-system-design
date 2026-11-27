// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 6: 4:1 Multiplexer
// Method 1: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux41_DF (
    input  wire i0,
    input  wire i1,
    input  wire i2,
    input  wire i3,
    input  wire s0,
    input  wire s1,
    output wire y
);

    // Continuous assignment using boolean SOP equation
    assign y = (i0 & (~s1) & (~s0)) |
               (i1 & (~s1) &   s0 ) |
               (i2 &   s1  & (~s0)) |
               (i3 &   s1  &   s0 );

endmodule
