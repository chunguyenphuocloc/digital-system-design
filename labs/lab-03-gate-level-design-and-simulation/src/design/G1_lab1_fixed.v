// G1_lab1_fixed.v - Corrected reference code for Lab 1 (Fixed all bugs from G1_lab1_buggy.v)
`timescale 1ns/1ps

module full_adder_STRU (
    input  wire A, B, Cin,
    output wire Sum, Carry
);
    wire x, y, z;
    xor g1 (x, A, B);
    xor g2 (Sum, x, Cin);
    and g3 (y, x, Cin);
    and g4 (z, A, B);
    or  g5 (Carry, y, z); // Bug 1 fixed: was 'or g5(Carry,x,y);', now correctly ORs y and z
endmodule

module full_adder_BH1 (
    input  wire A, B, Cin,
    output reg  S, Cout
);
    // Bug 2 fixed: added 'module' keyword and changed (A | B | Cin) to {A, B, Cin}
    always @(A or B or Cin) begin
        case ({A, B, Cin})
            3'b000: begin S = 0; Cout = 0; end
            3'b001: begin S = 1; Cout = 0; end
            3'b010: begin S = 1; Cout = 0; end
            3'b011: begin S = 0; Cout = 1; end
            3'b100: begin S = 1; Cout = 0; end
            3'b101: begin S = 0; Cout = 1; end
            3'b110: begin S = 0; Cout = 1; end
            3'b111: begin S = 1; Cout = 1; end
        endcase
    end
endmodule

module mux41beh_v1 (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output reg        y
);
    // Bug 3 fixed: logical && and correct index ordering
    always @(in, s) begin
        if (s[1] == 0 && s[0] == 0)      y = in[0];
        else if (s[1] == 0 && s[0] == 1) y = in[1];
        else if (s[1] == 1 && s[0] == 0) y = in[2];
        else                             y = in[3];
    end
endmodule

module allgate_BH (
    input  wire a, b,
    output reg  yand, yor, ynot, ynand, ynor, yxor, yxnor
);
    // Bug 4 fixed: removed illegal 'assign' keywords inside procedural always block
    always @(*) begin
        yand  = a & b;
        yor   = a | b;
        ynot  = ~a;
        ynand = ~(a & b);
        ynor  = ~(a | b);
        yxor  = a ^ b;
        yxnor = ~(a ^ b);
    end
endmodule

module lab1_ex1 (
    input  wire [17:0] SW,
    output wire [7:0]  LEDG,
    output wire [17:0] LEDR
);
    assign LEDR = SW;
    // Bug 5 fixed: Named port mapping prevents wire shift; LEDG[6] mapped to yand
    allgate_BH DUT (
        .a     (SW[1]),
        .b     (SW[2]),
        .yand  (LEDG[6]),
        .yor   (LEDG[5]),
        .ynot  (LEDG[4]),
        .ynand (LEDG[3]),
        .ynor  (LEDG[2]),
        .yxor  (LEDG[1]),
        .yxnor (LEDG[0])
    );
endmodule
