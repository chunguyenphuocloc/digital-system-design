// Example 03 DUT: Parameterized Up/Down Counter
module counter #(parameter int W = 4) (
  input  logic         clk,
  input  logic         rst_n,
  input  logic         en,
  input  logic         up,
  output logic [W-1:0] count,
  output logic         at_max
);
  logic [W-1:0] next;

  always_comb begin
    unique case ({en, up})
      2'b11:   next = count + 1'b1;
      2'b10:   next = count - 1'b1;
      default: next = count;
    endcase
  end

  assign at_max = (count == '1);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) count <= '0;
    else        count <= next;
  end
endmodule
