// Example 04 DUT: Registered 8-bit Adder (9-bit sum, latency 1)
`timescale 1ns/1ps
module adder_reg (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       in_valid,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic [8:0] sum,
  output logic       out_valid
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sum       <= '0;
      out_valid <= 1'b0;
    end else begin
      sum       <= {1'b0, a} + {1'b0, b};
      out_valid <= in_valid;
    end
  end
endmodule
