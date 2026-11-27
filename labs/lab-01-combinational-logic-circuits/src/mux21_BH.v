// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 5: 2:1 Multiplexer
// Method 2: Behavioral Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

module mux21_BH (
    input  wire i0,
    input  wire i1,
    input  wire sel,
    output reg  y
);

    // Behavioral description using procedural if-else
    always @(*) begin
        if (sel == 1'b0)
            y = i0;
        else
            y = i1;
    end

endmodule
