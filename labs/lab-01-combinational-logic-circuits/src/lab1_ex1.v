// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 1: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[1]: Input 'a'
//   - SW[2]: Input 'b'
//   - SW[17:0]: Mirror to LEDR[17:0] for clear visual status
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[6]: yand   (a AND b)
//   - LEDG[5]: yor    (a OR b)
//   - LEDG[4]: ynot   (NOT a)
//   - LEDG[3]: ynand  (a NAND b)
//   - LEDG[2]: ynor   (a NOR b)
//   - LEDG[1]: yxor   (a XOR b)
//   - LEDG[0]: yxnor  (a XNOR b)
//   - LEDG[7]: 1'b0   (Unused green LED grounded)
// ============================================================================

module lab1_ex1 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switches to red LEDs for instant visual feedback on hardware
    assign LEDR = SW;

    // Unused LEDG bit tied to ground
    assign LEDG[7] = 1'b0;

    // Instantiate DUT using named port mapping to eliminate port-mismatch bugs
    // (You can easily switch between allgate_DF, allgate_BH, or allgate_GL)
    allgate_DF DUT (
        .a     (SW[1]),
        .b     (SW[2]),
        .yand  (LEDG[6]),
        .yor   (LEDG[5]),
        .ynot  (LEDG[4]),
        .ynand (LEDG[3]),
        .ynor  (LEDG[2]),
        .yxor  (LEDG[1]),
        .yxnor (LEDG[0])
    );

endmodule
