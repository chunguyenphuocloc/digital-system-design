`timescale 1ns/1ps
// Problem D6: 8:1 Multiplexer in two styles: case statement & tree of 2:1 muxes
module mux2_1b (
    input  d0, d1, s,
    output y
);
    assign y = s ? d1 : d0;
endmodule

module mux8_case (
    input  [7:0] d,
    input  [2:0] s,
    output reg   y
);
    always @(*) begin
        case (s)
            3'd0: y = d[0];
            3'd1: y = d[1];
            3'd2: y = d[2];
            3'd3: y = d[3];
            3'd4: y = d[4];
            3'd5: y = d[5];
            3'd6: y = d[6];
            default: y = d[7];
        endcase
    end
endmodule

module mux8_tree (
    input  [7:0] d,
    input  [2:0] s,
    output       y
);
    wire m0, m1, m2, m3, n0, n1;
    mux2_1b u0 (d[0], d[1], s[0], m0);
    mux2_1b u1 (d[2], d[3], s[0], m1);
    mux2_1b u2 (d[4], d[5], s[0], m2);
    mux2_1b u3 (d[6], d[7], s[0], m3);
    mux2_1b u4 (m0,   m1,   s[1], n0);
    mux2_1b u5 (m2,   m3,   s[1], n1);
    mux2_1b u6 (n0,   n1,   s[2], y);
endmodule
