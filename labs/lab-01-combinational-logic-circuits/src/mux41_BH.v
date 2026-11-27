// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 6: 4:1 Multiplexer
// Method 2: Behavioral Modeling (case and if-else constructs)
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux41_BH (
    input  wire i0,
    input  wire i1,
    input  wire i2,
    input  wire i3,
    input  wire s0,
    input  wire s1,
    output reg  y
);

    // Procedural block using case statement on concatenated select lines {s1, s0}
    always @(*) begin
        case ({s1, s0})
            2'b00: y = i0;
            2'b01: y = i1;
            2'b10: y = i2;
            2'b11: y = i3;
            default: y = 1'b0;
        endcase
    end

endmodule
