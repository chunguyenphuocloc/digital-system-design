// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 2: Half Adder Circuit
// Method 2: Behavioral Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module half_adder_BH (
    input  wire a,
    input  wire b,
    output reg  s,
    output reg  Cout
);

    always @(*) begin
        s    = a ^ b;
        Cout = a & b;
    end

endmodule
