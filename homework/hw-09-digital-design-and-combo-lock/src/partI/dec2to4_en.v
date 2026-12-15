`timescale 1ns/1ps
// Problem I1: 2:4 Decoder with active-high enable
module dec2to4_en (
    input            en,
    input      [1:0] a,
    output reg [3:0] y
);
    always @(*) begin
        if (!en) y = 4'b0000;
        else case (a)
            2'b00:   y = 4'b0001;
            2'b01:   y = 4'b0010;
            2'b10:   y = 4'b0100;
            default: y = 4'b1000;
        endcase
    end
endmodule
