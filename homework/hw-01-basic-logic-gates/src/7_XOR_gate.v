// ============================================
// XOR Gate: X = A xor B  (X = A'B + AB')
// ============================================
module xor_gate(
    input A,
    input B,
    output X
);
    assign X = A ^ B;
endmodule

// ============================================
// Testbench for XOR Gate
// ============================================
module xor_gate_tb;
    reg A, B;
    wire X;

    xor_gate uut (.A(A), .B(B), .X(X));

    initial begin
        $display("A B | X");
        $display("-------");
        A = 0; B = 0; #10 $display("%b %b | %b", A, B, X);
        A = 0; B = 1; #10 $display("%b %b | %b", A, B, X);
        A = 1; B = 0; #10 $display("%b %b | %b", A, B, X);
        A = 1; B = 1; #10 $display("%b %b | %b", A, B, X);
        $finish;
    end
endmodule
