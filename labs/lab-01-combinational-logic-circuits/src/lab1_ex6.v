// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 6: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[0]: Data Input 0 (i0)
//   - SW[1]: Data Input 1 (i1)
//   - SW[2]: Data Input 2 (i2)
//   - SW[3]: Data Input 3 (i3)
//   - SW[4]: Select Input bit 0 (s0)
//   - SW[5]: Select Input bit 1 (s1)
//   - SW[17:0]: Mirror to LEDR[17:0] for instant switch visual feedback
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[0]: Multiplexer Output (y)
//   - LEDG[7:1]: 7'b0 (Turn off unused green LEDs)
// ============================================================================

module lab1_ex6 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch inputs to red LEDs
    assign LEDR = SW;

    // Ground unused green LEDs
    assign LEDG[7:1] = 7'b0000000;

    // Instantiate 4:1 Multiplexer (Dataflow Model by default)
    mux41_DF DUT (
        .i0 (SW[0]),
        .i1 (SW[1]),
        .i2 (SW[2]),
        .i3 (SW[3]),
        .s0 (SW[4]),
        .s1 (SW[5]),
        .y  (LEDG[0])
    );

endmodule
