// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 2: Half Adder Circuit
// Method 1: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Equations:
//   Sum   = a ^ b
//   Carry = a & b
// ============================================================================

module half_adder_DF (
    input  wire a,
    input  wire b,
    output wire s,
    output wire Cout
);

    assign s    = a ^ b;
    assign Cout = a & b;

endmodule
