// Example 12 DUT: Synchronous 4 x 8-bit FIFO
// +define+BUG_COUNT : read-only when count == 2 does not decrement count
// +define+BUG_FULL  : full asserted one entry too late (count == DEPTH + 1)
`timescale 1ns/1ns
module fifo #(parameter int DEPTH = 4, parameter int W = 8) (
  input  logic         clk,
  input  logic         rst_n,
  input  logic         wr_en,
  input  logic         rd_en,
  input  logic [W-1:0] din,
  output logic [W-1:0] dout,
  output logic         full,
  output logic         empty,
  output logic [2:0]   count
);
  logic [W-1:0] mem [DEPTH];
  logic [1:0]   wptr, rptr;

`ifdef BUG_FULL
  assign full  = (count == 3'(DEPTH + 1));
`else
  assign full  = (count == 3'(DEPTH));
`endif
  assign empty = (count == 3'd0);
  assign dout  = mem[rptr];

  wire do_wr = wr_en && !full;
  wire do_rd = rd_en && !empty;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wptr  <= 2'd0;
      rptr  <= 2'd0;
      count <= 3'd0;
    end else begin
      if (do_wr) begin
        mem[wptr] <= din;
        wptr      <= wptr + 2'd1;
      end
      if (do_rd) begin
        rptr      <= rptr + 2'd1;
      end
      case ({do_wr, do_rd})
        2'b10: count <= count + 3'd1;
        2'b01: begin
`ifdef BUG_COUNT
          if (count != 3'd2) count <= count - 3'd1;
`else
          count <= count - 3'd1;
`endif
        end
        default: ; // 2'b00 or 2'b11: count unchanged
      endcase
    end
  end
endmodule
