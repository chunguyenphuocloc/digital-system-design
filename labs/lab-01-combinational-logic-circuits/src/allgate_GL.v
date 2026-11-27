// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 1: Write HDL Code to Realize All Logic Gates
// Method 3: Gate-Level (Structural) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module allgate_GL (
    input  wire a,
    input  wire b,
    output wire yand,
    output wire yor,
    output wire ynot,
    output wire ynand,
    output wire ynor,
    output wire yxor,
    output wire yxnor
);

    // Gate primitives: gate_type instance_name (output, input1, input2, ...)
    and  G1 (yand,  a, b);    // AND primitive
    or   G2 (yor,   a, b);    // OR primitive
    not  G3 (ynot,  a);       // NOT primitive
    nand G4 (ynand, a, b);    // NAND primitive
    nor  G5 (ynor,  a, b);    // NOR primitive
    xor  G6 (yxor,  a, b);    // XOR primitive
    xnor G7 (yxnor, a, b);    // XNOR primitive

endmodule
