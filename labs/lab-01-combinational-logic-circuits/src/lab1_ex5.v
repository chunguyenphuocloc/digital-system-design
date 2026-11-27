// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 5: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[0]: Data Input 0 (i0)
//   - SW[1]: Data Input 1 (i1)
//   - SW[2]: Select Input (sel)
//   - SW[17:0]: Mirror to LEDR[17:0] for visual feedback
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[0]: Multiplexer Output (y)
//   - LEDG[7:1]: 7'b0 (Turn off unused green LEDs)
// ============================================================================

module lab1_ex5 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch inputs to red LEDs for instant status check
    assign LEDR = SW;

    // Turn off unused green LEDs
    assign LEDG[7:1] = 7'b0000000;

    // Instantiate 2:1 Multiplexer (Dataflow Model by default)
    mux21_DF DUT (
        .i0  (SW[0]),
        .i1  (SW[1]),
        .sel (SW[2]),
        .y   (LEDG[0])
    );

endmodule
