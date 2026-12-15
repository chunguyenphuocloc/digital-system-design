`timescale 1ns/1ns
module pipe3 (input logic clk, rst_n, vin, input logic [7:0] din, output logic vout, output logic [9:0] dout);
  logic [3:0] v; logic [9:0] s1, s2, s3, s4;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin v <= '0; s1 <= 0; s2 <= 0; s3 <= 0; s4 <= 0; end
    else begin v <= {v[2:0], vin}; s1 <= 10'(din)*10'd3; s2 <= s1+10'd1; s3 <= s2; s4 <= s3; end
  assign vout = v[3]; assign dout = s4;
endmodule
