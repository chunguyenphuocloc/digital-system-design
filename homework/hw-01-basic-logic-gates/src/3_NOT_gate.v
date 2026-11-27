// ============================================
// NOT (Inverter) Gate: X = A'
// ============================================
module not_gate(
    input A,
    output X
);
    assign X = ~A;
endmodule

// ============================================
// Testbench for NOT Gate
// ============================================
module not_gate_tb;
    reg A;
    wire X;

    not_gate uut (.A(A), .X(X));

    initial begin
        $display("A | X");
        $display("-----");
        A = 0; #10 $display("%b | %b", A, X);
        A = 1; #10 $display("%b | %b", A, X);
        $finish;
    end
endmodule
