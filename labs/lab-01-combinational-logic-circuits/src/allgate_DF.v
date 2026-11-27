// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 1: Write HDL Code to Realize All Logic Gates
// Method 1: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module allgate_DF (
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

    // Continuous assignment using Boolean operators
    assign yand  = a & b;         // AND Operation
    assign yor   = a | b;         // OR Operation
    assign ynot  = ~a;            // NOT Operation (inverting 'a')
    assign ynand = ~(a & b);      // NAND Operation
    assign ynor  = ~(a | b);      // NOR Operation
    assign yxor  = a ^ b;         // XOR Operation
    assign yxnor = ~(a ^ b);      // XNOR Operation

endmodule
