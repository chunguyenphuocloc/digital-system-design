`timescale 1ns/1ps
// P03: Programmable N-bit shift-register pattern detector (no state diagram)
// Keeps last N-1 bits in window; z = 1 when {window, din} == pattern and >= N bits arrived.
module det_sr #(
    parameter integer N = 4
)(
    input          clk,
    input          reset,
    input          din,
    input  [N-1:0] pattern,
    output         z
);
  reg [N-2:0] window;
  reg [7:0]   valid_cnt; // saturating counter up to N-1 previously received bits

  always @(posedge clk) begin
    if (reset) begin
      window    <= {(N-1){1'b0}};
      valid_cnt <= 8'd0;
    end else begin
      window <= {window[N-3:0], din};
      if (valid_cnt < (N - 1))
        valid_cnt <= valid_cnt + 8'd1;
    end
  end

  assign z = (valid_cnt >= (N - 1)) && ({window, din} == pattern);
endmodule
