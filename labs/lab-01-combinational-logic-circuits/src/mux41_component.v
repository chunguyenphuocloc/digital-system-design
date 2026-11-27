// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 7: 4:1 Multiplexer Component for 16:1 Structural Multiplexer
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux41_component (
    input  wire [3:0] in,
    input  wire [1:0] sel,
    output wire       y
);

    // Continuous assignment implementing 4:1 multiplexing
    assign y = (in[0] & (~sel[1]) & (~sel[0])) |
               (in[1] & (~sel[1]) &   sel[0] ) |
               (in[2] &   sel[1]  & (~sel[0])) |
               (in[3] &   sel[1]  &   sel[0] );

endmodule
