// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[0]: Input 'A'
//   - SW[1]: Input 'B'
//   - SW[2]: Input 'Cin'
//   - SW[17:0]: Mirror to LEDR[17:0]
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[0]: Sum (S)
//   - LEDG[1]: Carry Out (Cout)
//   - LEDG[7:2]: 6'b0 (Turn off unused LEDs)
// ============================================================================

module lab1_ex3 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch states to red LEDs
    assign LEDR = SW;

    // Ground unused green LEDs
    assign LEDG[7:2] = 6'b000000;

    // Instantiate Full Adder DUT (using Dataflow model by default)
    full_adder_DF DUT (
        .a    (SW[0]),
        .b    (SW[1]),
        .cin  (SW[2]),
        .S    (LEDG[0]),
        .Cout (LEDG[1])
    );

endmodule
