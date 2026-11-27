// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 4: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[3:0]: 4-bit Operand A
//   - SW[7:4]: 4-bit Operand B
//   - SW[8]:   Carry-in (Cin)
//   - SW[17:0]: Mirror to LEDR[17:0] for visual switch status
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[3:0]: 4-bit Sum (S)
//   - LEDG[4]:   Carry Out (Cout)
//   - LEDG[7:5]: 3'b0 (Turn off unused LEDs)
// ============================================================================

module lab1_ex4 (
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch states to red LEDs
    assign LEDR = SW;

    // Ground unused green LEDs
    assign LEDG[7:5] = 3'b000;

    // Instantiate 4-Bit Ripple Carry Adder (Structural Model)
    four_bit_adder_STRU DUT (
        .cin  (SW[8]),
        .a    (SW[3:0]),
        .b    (SW[7:4]),
        .s    (LEDG[3:0]),
        .cout (LEDG[4])
    );

endmodule
