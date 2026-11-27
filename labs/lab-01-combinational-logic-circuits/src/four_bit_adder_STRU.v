// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 4: 4-Bit Ripple Carry Adder Circuit
// Method 1: Structural (Hierarchical Gate-Level) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

// 1-Bit Full Adder Component
module full_adder_component (
    input  wire A,
    input  wire B,
    input  wire Cin,
    output wire Sum,
    output wire Carry
);
    wire x, y, z;

    xor g1 (x,     A, B);
    xor g2 (Sum,   x, Cin);
    and g3 (y,     x, Cin);
    and g4 (z,     A, B);
    or  g5 (Carry, y, z);
endmodule

// 4-Bit Ripple Carry Adder Module
module four_bit_adder_STRU (
    input  wire       cin,
    input  wire [3:0] a,
    input  wire [3:0] b,
    output wire [3:0] s,
    output wire       cout
);
    wire [2:0] w_carry;

    // Cascade 4 1-bit full adders in a ripple-carry chain
    full_adder_component C1 (.A(a[0]), .B(b[0]), .Cin(cin),        .Sum(s[0]), .Carry(w_carry[0]));
    full_adder_component C2 (.A(a[1]), .B(b[1]), .Cin(w_carry[0]), .Sum(s[1]), .Carry(w_carry[1]));
    full_adder_component C3 (.A(a[2]), .B(b[2]), .Cin(w_carry[1]), .Sum(s[2]), .Carry(w_carry[2]));
    full_adder_component C4 (.A(a[3]), .B(b[3]), .Cin(w_carry[2]), .Sum(s[3]), .Carry(cout));

endmodule
