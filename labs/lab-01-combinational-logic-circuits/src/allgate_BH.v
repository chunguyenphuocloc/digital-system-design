// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 1: Write HDL Code to Realize All Logic Gates
// Method 2: Behavioral Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// NOTE: Corrected standard procedural assignment '=' inside always block
//       (The original doc mistakenly had 'assign' inside the always block).
// ============================================================================

module allgate_BH (
    input  wire a,
    input  wire b,
    output reg  yand,
    output reg  yor,
    output reg  ynot,
    output reg  ynand,
    output reg  ynor,
    output reg  yxor,
    output reg  yxnor
);

    always @(*) begin
        yand  = a & b;         // AND Operation
        yor   = a | b;         // OR Operation
        ynot  = ~a;            // NOT Operation
        ynand = ~(a & b);      // NAND Operation
        ynor  = ~(a | b);      // NOR Operation
        yxor  = a ^ b;         // XOR Operation
        yxnor = ~(a ^ b);      // XNOR Operation
    end

endmodule
