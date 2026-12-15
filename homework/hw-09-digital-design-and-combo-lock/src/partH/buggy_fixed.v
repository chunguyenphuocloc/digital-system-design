`timescale 1ns/1ps
// Problem H1: All 4 bugs fixed (no latch, non-blocking in seq, full 8-bit sum, single driver for q)
module buggy_fixed (
    input            clk, reset, sel,
    input      [7:0] a, b,
    output reg [7:0] y, q,
    output     [7:0] sum
);
    // Fix (1): default assignment prevents inferred latch
    always @(*) begin
        if (sel) y = a;
        else     y = b;
    end

    // Fix (2) & (4): single clocked process with async reset and non-blocking assignments
    always @(posedge clk or posedge reset) begin
        if (reset) q <= 8'd0;
        else       q <= a + 8'd1;
    end

    // Fix (3): full 8-bit addition without truncating through a 4-bit wire
    assign sum = a + b;
endmodule
