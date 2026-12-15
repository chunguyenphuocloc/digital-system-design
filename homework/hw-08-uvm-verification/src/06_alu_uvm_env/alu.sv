module alu (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic [1:0] op,
  input  logic       valid_in,
  output logic [8:0] result,
  output logic       valid_out
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      result    <= 9'd0;
      valid_out <= 1'b0;
    end else begin
      valid_out <= valid_in;
      if (valid_in) begin
        case (op)
          2'd0: begin
`ifdef BUG
            if (a == 8'd255)
              result <= {1'b0, b};             // injected bug: ADD with a==255 returns b
            else
              result <= {1'b0, a} + {1'b0, b};
`else
            result <= {1'b0, a} + {1'b0, b};
`endif
          end
          2'd1: result <= {1'b0, a} - {1'b0, b};
          2'd2: result <= {1'b0, (a & b)};
          2'd3: result <= {1'b0, (a | b)};
        endcase
      end
    end
  end
endmodule
