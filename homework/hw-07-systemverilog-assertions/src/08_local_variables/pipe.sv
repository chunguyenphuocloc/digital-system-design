// Example 08 DUT: 3-stage pipeline computing dout = din * 3 + 1
// +define+BUG: s2 == 301 (i.e. din == 100) outputs 0
`timescale 1ns/1ns
module pipe3 (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       vin,
  input  logic [7:0] din,
  output logic       vout,
  output logic [9:0] dout
);
  logic [2:0] v;
  logic [9:0] s1, s2, s3;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      v  <= 3'b000;
      s1 <= 10'd0; s2 <= 10'd0; s3 <= 10'd0;
    end else begin
      v  <= {v[1:0], vin};
      s1 <= 10'(din) * 10'd3;
      s2 <= s1 + 10'd1;
`ifdef BUG
      s3 <= (s2 == 10'd301) ? 10'd0 : s2;
`else
      s3 <= s2;
`endif
    end
  end
  assign vout = v[2];
  assign dout = s3;
endmodule
