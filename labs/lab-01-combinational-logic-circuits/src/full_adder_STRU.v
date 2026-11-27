// ============================================================================
// Digital System Design Laboratory - Lab 1
// Experiment 3: Full Adder Circuit
// Method 3: Gate-Level (Structural) Modeling
// Target Board: Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// NOTE ON CORRECTIONS FROM TEACHER'S CODE:
//   1. Fixed case-sensitivity bug: Teacher wrote 'a,b,cin,Cum,Carry' in port list
//      but declared 'A,B,Cin,Sum,Carry'. Unified all ports to uppercase (A, B, Cin, Sum, Carry).
//   2. Fixed schematic connection bug: Gate 5 was written as 'or g5(Carry, x, y);'.
//      According to the circuit schematic (image5.png):
//        x = A ^ B
//        y = x & Cin
//        z = A & B
//        Carry = y | z
//      Therefore, gate 5 inputs MUST be (y, z), NOT (x, y).
// ============================================================================

module full_adder_STRU (
    input  wire A,
    input  wire B,
    input  wire Cin,
    output wire Sum,
    output wire Carry
);

    wire x, y, z;

    xor g1 (x,     A, B);      // Intermediate sum
    xor g2 (Sum,   x, Cin);    // Final sum
    and g3 (y,     x, Cin);    // Carry generation 1
    and g4 (z,     A, B);      // Carry generation 2
    or  g5 (Carry, y, z);      // Final carry: y | z (CORRECTED from teacher's x | y)

endmodule
