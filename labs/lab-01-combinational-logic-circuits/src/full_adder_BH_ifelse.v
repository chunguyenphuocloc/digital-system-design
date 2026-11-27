// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Full Adder Circuit
// Method 2b: Behavioral Modeling Using 'if-else' Tree
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// NOTE ON CORRECTIONS FROM TEACHER'S CODE:
//   - Removed duplicate 'endmodule' keyword at the end of the teacher's code.
// ============================================================================

module full_adder_BH_ifelse (
    input  wire A,
    input  wire B,
    input  wire Cin,
    output reg  S,
    output reg  Cout
);

    always @(*) begin
        if (A == 0 && B == 0 && Cin == 0) begin
            S = 0; Cout = 0;
        end
        else if (A == 0 && B == 0 && Cin == 1) begin
            S = 1; Cout = 0;
        end
        else if (A == 0 && B == 1 && Cin == 0) begin
            S = 1; Cout = 0;
        end
        else if (A == 0 && B == 1 && Cin == 1) begin
            S = 0; Cout = 1;
        end
        else if (A == 1 && B == 0 && Cin == 0) begin
            S = 1; Cout = 0;
        end
        else if (A == 1 && B == 0 && Cin == 1) begin
            S = 0; Cout = 1;
        end
        else if (A == 1 && B == 1 && Cin == 0) begin
            S = 0; Cout = 1;
        end
        else begin // A == 1 && B == 1 && Cin == 1
            S = 1; Cout = 1;
        end
    end

endmodule
