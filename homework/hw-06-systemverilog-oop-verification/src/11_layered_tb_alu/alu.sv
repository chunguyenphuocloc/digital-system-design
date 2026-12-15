// Example 11 DUT: Registered 8-bit ALU (latency 1)
// +define+BUG: ADD with a == 255 returns b (carry and a are lost)
`timescale 1ns/1ns
module alu (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       valid_in,
  input  logic [1:0] op,
  input  logic [7:0] a,
  input  logic [7:0] b,
  output logic       valid_out,
  output logic [8:0] result
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      valid_out <= 1'b0;
      result    <= 9'd0;
    end else begin
      valid_out <= valid_in;
      if (valid_in) begin
        case (op)
          2'b00: begin
`ifdef BUG
            result <= (a == 8'd255) ? {1'b0, b} : ({1'b0, a} + {1'b0, b});
`else
            result <= {1'b0, a} + {1'b0, b};
`endif
          end
          2'b01:   result <= {1'b0, a} - {1'b0, b};
          2'b10:   result <= {1'b0, (a & b)};
          default: result <= {1'b0, (a | b)};
        endcase
      end
    end
  end
endmodule
