// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 7: Top-Level Module for Terasic DE2-115 Kit
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// Inputs:
//   - SW[15:0]: 16 Data Inputs (in[15:0])
//   - SW[17:16]: Upper Select lines (sel[3:2])
//   - KEY[1:0]: Lower Select pushbuttons (sel[1:0] = ~KEY[1:0], active-low)
//   - SW[17:0]: Mirrored to LEDR[17:0] for switch position monitoring
// Outputs:
//   - LEDR[17:0]: Mirrored switch positions
//   - LEDG[3:0]: Current 4-bit Select Channel (sel[3:0])
//   - LEDG[7]: 16:1 Multiplexer Output (y)
//   - LEDG[6:4]: 3'b0 (Turn off unused green LEDs)
// ============================================================================

module lab1_ex7 (
    input  wire [17:0] SW,
    input  wire [1:0]  KEY,
    output wire [17:0] LEDR,
    output wire [7:0]  LEDG
);

    // Mirror all switch inputs to red LEDs
    assign LEDR = SW;

    // Construct 4-bit select vector:
    // sel[3:2] controlled by toggle switches SW[17:16]
    // sel[1:0] controlled by pushbuttons KEY[1:0] (inverted because pushbuttons are active-low)
    wire [3:0] sel;
    assign sel = {SW[17:16], ~KEY[1:0]};

    // Visual indicators:
    assign LEDG[3:0] = sel;      // Display active selected channel (0 to 15)
    assign LEDG[6:4] = 3'b000;   // Ground unused LEDs

    // Instantiate 16:1 Multiplexer Structural Model (DUT)
    mux16to1_STRU DUT (
        .in  (SW[15:0]),
        .sel (sel),
        .y   (LEDG[7])
    );

endmodule
