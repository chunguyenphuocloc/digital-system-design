// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 2: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[0]: Input 'a'
//   - SW[1]: Input 'b'
//   - SW[17:0]: Mirror to LEDR[17:0]
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[0]: Sum (s)
//   - LEDG[1]: Carry Out (Cout)
//   - LEDG[7:2]: 6'b0 (Turn off unused LEDs)
// ============================================================================

module lab1_ex2 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch states to red LEDs
    assign LEDR = SW;

    // Ground unused green LEDs
    assign LEDG[7:2] = 6'b000000;

    // Instantiate Half Adder DUT (using Dataflow model by default)
    half_adder_DF DUT (
        .a    (SW[0]),
        .b    (SW[1]),
        .s    (LEDG[0]),
        .Cout (LEDG[1])
    );

endmodule
