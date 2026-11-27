`timescale 1ns/1ps
// P02: Two Mealy 101 detectors in one module:
//   - Overlapping (zo, cnt_o): closing 1 of 101 transitions S10 -> S1
//   - Non-overlapping (zn, cnt_n): closing 1 of 101 transitions S10 -> S_IDLE
module count101 (
    input            clk,
    input            reset,
    input            din,
    output           zo,
    output           zn,
    output reg [7:0] cnt_o,
    output reg [7:0] cnt_n
);
  localparam [1:0] S_IDLE = 2'd0,
                   S_1    = 2'd1,
                   S_10   = 2'd2;

  reg [1:0] state_o, next_o;
  reg [1:0] state_n, next_n;

  // Block 1: State registers and 8-bit match counters
  always @(posedge clk) begin
    if (reset) begin
      state_o <= S_IDLE;
      state_n <= S_IDLE;
      cnt_o   <= 8'd0;
      cnt_n   <= 8'd0;
    end else begin
      state_o <= next_o;
      state_n <= next_n;
      if (zo) cnt_o <= cnt_o + 8'd1;
      if (zn) cnt_n <= cnt_n + 8'd1;
    end
  end

  // Block 2A: Next-state logic for OVERLAPPING 101 detector
  always @(*) begin
    case (state_o)
      S_IDLE:  next_o = din ? S_1    : S_IDLE;
      S_1:     next_o = din ? S_1    : S_10;
      S_10:    next_o = din ? S_1    : S_IDLE; // <-- Overlapping arrow: S_10 --(1/1)--> S_1
      default: next_o = S_IDLE;
    endcase
  end

  // Block 2B: Next-state logic for NON-OVERLAPPING 101 detector
  always @(*) begin
    case (state_n)
      S_IDLE:  next_n = din ? S_1    : S_IDLE;
      S_1:     next_n = din ? S_1    : S_10;
      S_10:    next_n = din ? S_IDLE : S_IDLE; // <-- Non-overlapping arrow: S_10 --(1/1)--> S_IDLE
      default: next_n = S_IDLE;
    endcase
  end

  // Block 3: Mealy outputs
  assign zo = (state_o == S_10) && (din == 1'b1);
  assign zn = (state_n == S_10) && (din == 1'b1);
endmodule
