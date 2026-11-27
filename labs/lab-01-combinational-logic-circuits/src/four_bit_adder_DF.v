// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 4: 4-Bit Ripple Carry Adder Circuit
// Method 2: Dataflow Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module Four_bit_Adder_DF (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);

    wire [4:0] temp;

    assign temp = A + B + Cin;
    assign Sum  = temp[3:0];
    assign Cout = temp[4];

endmodule
