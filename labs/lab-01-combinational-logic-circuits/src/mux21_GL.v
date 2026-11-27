// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 5: 2:1 Multiplexer
// Method 3: Structural (Gate-Level) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux21_GL (
    input  wire i0,
    input  wire i1,
    input  wire sel,
    output wire y
);

    wire net1, net2, net3;

    // Gate-level implementation using NOT, AND, and OR primitives
    not g1 (net1, sel);
    and g2 (net2, i1, sel);
    and g3 (net3, i0, net1);
    or  g4 (y, net3, net2);

endmodule
