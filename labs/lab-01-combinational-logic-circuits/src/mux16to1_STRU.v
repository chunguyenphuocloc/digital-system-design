// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 7: 16:1 Multiplexer
// Structural Modeling from Five 4:1 Multiplexer Modules
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux16to1_STRU (
    input  wire [15:0] in,
    input  wire [3:0]  sel,
    output wire        y
);

    wire [3:0] stage1_out;

    // ------------------------------------------------------------------------
    // Stage 1: Four 4:1 Multiplexers
    // Each MUX selects 1 of 4 inputs controlled by lower select bits sel[1:0]
    // ------------------------------------------------------------------------
    mux41_component MUX0 (
        .in  (in[3:0]),
        .sel (sel[1:0]),
        .y   (stage1_out[0])
    );

    mux41_component MUX1 (
        .in  (in[7:4]),
        .sel (sel[1:0]),
        .y   (stage1_out[1])
    );

    mux41_component MUX2 (
        .in  (in[11:8]),
        .sel (sel[1:0]),
        .y   (stage1_out[2])
    );

    mux41_component MUX3 (
        .in  (in[15:12]),
        .sel (sel[1:0]),
        .y   (stage1_out[3])
    );

    // ------------------------------------------------------------------------
    // Stage 2: Fifth 4:1 Multiplexer
    // Selects 1 of the 4 intermediate stage outputs using upper select bits sel[3:2]
    // ------------------------------------------------------------------------
    mux41_component MUX4 (
        .in  (stage1_out),
        .sel (sel[3:2]),
        .y   (y)
    );

endmodule
