// ============================================
// Buffer: X = A
// ============================================
module buffer_gate(
    input A,
    output X
);
    assign X = A;
endmodule

// ============================================
// Testbench for Buffer
// ============================================
module buffer_gate_tb;
    reg A;
    wire X;

    buffer_gate uut (.A(A), .X(X));

    initial begin
        $display("A | X");
        $display("-----");
        A = 0; #10 $display("%b | %b", A, X);
        A = 1; #10 $display("%b | %b", A, X);
        $finish;
    end
endmodule
