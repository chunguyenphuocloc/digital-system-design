// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 5: 2:1 Multiplexer
// Method 1: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux21_DF (
    input  wire i0,
    input  wire i1,
    input  wire sel,
    output wire y
);

    // Dataflow expression for 2:1 Multiplexer
    assign y = (i0 & (~sel)) | (i1 & sel);

endmodule
