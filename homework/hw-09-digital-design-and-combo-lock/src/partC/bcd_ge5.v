`timescale 1ns/1ps
// Problem C3: BCD >= 5 detector (d3 d2 d1 d0 in 0..9; 10..15 don't care)
// Minimal SOP from K-map: y = d3 | (d2 & d1) | (d2 & d0)
module bcd_ge5 (
    input  [3:0] d,
    output       y
);
    assign y = d[3] | (d[2] & d[1]) | (d[2] & d[0]);
endmodule
