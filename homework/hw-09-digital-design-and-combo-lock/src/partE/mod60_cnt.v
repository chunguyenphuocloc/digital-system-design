`timescale 1ns/1ps
// Problem E4: Modulo-60 counter (0..59) with enable, async reset, and carry output
module mod60_cnt (
    input            clk, reset, en,
    output reg [5:0] q,
    output           carry
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            q <= 6'd0;
        else if (en) begin
            if (q == 6'd59) q <= 6'd0;
            else            q <= q + 6'd1;
        end
    end
    assign carry = (q == 6'd59) & en;
endmodule
