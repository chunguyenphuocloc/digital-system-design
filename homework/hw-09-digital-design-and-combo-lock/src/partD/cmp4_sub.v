`timescale 1ns/1ps
// Problem D7: 4-bit unsigned magnitude comparator using a 5-bit subtractor
// {borrow, diff} = {1'b0, a} - {1'b0, b}
// When a < b, subtraction borrows from bit 4 -> borrow = 1 -> LT = 1
module cmp4_sub (
    input  [3:0] a, b,
    output       eq, gt, lt
);
    wire [4:0] sub = {1'b0, a} - {1'b0, b};
    wire       borrow = sub[4];
    wire       zero   = (sub[3:0] == 4'b0000);
    assign lt = borrow;
    assign eq = (~borrow) & zero;
    assign gt = (~borrow) & (~zero);
endmodule
