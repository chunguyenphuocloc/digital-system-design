// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Full Adder Circuit
// Method 1: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Equations:
//   Sum   = a ^ b ^ cin
//   Cout  = (a & b) | (b & cin) | (a & cin)
// ============================================================================

module full_adder_DF (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire S,
    output wire Cout
);

    assign S    = a ^ b ^ cin;
    assign Cout = (a & b) | (b & cin) | (a & cin);

endmodule
