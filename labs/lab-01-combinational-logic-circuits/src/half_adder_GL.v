// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 2: Half Adder Circuit
// Method 3: Gate-Level (Structural) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module half_adder_GL (
    input  wire a,
    input  wire b,
    output wire s,
    output wire Cout
);

    xor G1 (s,    a, b);
    and G2 (Cout, a, b);

endmodule
