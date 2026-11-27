// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 6: 4:1 Multiplexer
// Method 3: Structural (Gate-Level) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux41_STRU (
    input  wire i0,
    input  wire i1,
    input  wire i2,
    input  wire i3,
    input  wire s0,
    input  wire s1,
    output wire y
);

    wire n_s0, n_s1;
    wire a0, a1, a2, a3;

    // Gate-level structure using inverter, AND gates, and OR gate
    not g0 (n_s0, s0);
    not g1 (n_s1, s1);

    and g2 (a0, i0, n_s0, n_s1);
    and g3 (a1, i1, n_s1, s0);
    and g4 (a2, i2, s1,   n_s0);
    and g5 (a3, i3, s1,   s0);

    or  g6 (y, a0, a1, a2, a3);

endmodule
