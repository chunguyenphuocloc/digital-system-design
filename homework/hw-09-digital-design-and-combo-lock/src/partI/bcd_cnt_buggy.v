`timescale 1ns/1ps
// Problem I2: BCD counter with injected bug (wraps at 10 instead of 9)
module bcd_cnt_buggy #(parameter BUG = 1) (
    input            clk, reset, en,
    output reg [3:0] q
);
    localparam [3:0] LIMIT = (BUG != 0) ? 4'd10 : 4'd9;
    always @(posedge clk or posedge reset) begin
        if (reset)           q <= 4'd0;
        else if (en) begin
            if (q == LIMIT)  q <= 4'd0;
            else             q <= q + 4'd1;
        end
    end
endmodule
