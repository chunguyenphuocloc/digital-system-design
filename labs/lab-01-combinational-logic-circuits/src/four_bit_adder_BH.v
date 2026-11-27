// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 4: 4-Bit Ripple Carry Adder Circuit
// Method 3: Behavioral Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module four_bit_adder_BH (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output reg  [3:0] Sum,
    output reg        Cout
);

    always @(*) begin
        {Cout, Sum} = A + B + Cin;
    end

endmodule
