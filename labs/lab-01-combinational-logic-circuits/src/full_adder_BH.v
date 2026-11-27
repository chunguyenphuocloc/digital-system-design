// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Full Adder Circuit
// Method 2c: Behavioral Modeling Using Operators
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module full_adder_BH (
    input  wire a,
    input  wire b,
    input  wire cin,
    output reg  sum,
    output reg  carry
);

    always @(*) begin
        sum   = a ^ b ^ cin;
        carry = (a & b) | (b & cin) | (cin & a);
    end

endmodule
