// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Full Adder Circuit
// Method 2a: Behavioral Modeling Using 'case' Statement
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// NOTE ON CORRECTIONS FROM TEACHER'S CODE:
//   1. Added missing 'module' keyword at line 1.
//   2. Added missing 'endmodule' at the end.
//   3. Changed buggy bitwise OR 'case (A | B | Cin)' to vector concatenation
//      'case ({A, B, Cin})' so all 8 states (000 to 111) can be evaluated.
// ============================================================================

module full_adder_BH_case (
    input  wire A,
    input  wire B,
    input  wire Cin,
    output reg  S,
    output reg  Cout
);

    always @(*) begin
        case ({A, B, Cin})
            3'b000: begin S = 0; Cout = 0; end
            3'b001: begin S = 1; Cout = 0; end
            3'b010: begin S = 1; Cout = 0; end
            3'b011: begin S = 0; Cout = 1; end
            3'b100: begin S = 1; Cout = 0; end
            3'b101: begin S = 0; Cout = 1; end
            3'b110: begin S = 0; Cout = 1; end
            3'b111: begin S = 1; Cout = 1; end
            default: begin S = 0; Cout = 0; end
        endcase
    end

endmodule
