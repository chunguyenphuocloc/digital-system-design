`timescale 1ns/1ps
// P01: Overlapping 0110 detector - 5-state MOORE machine
// States remember longest matched prefix: S_IDLE, S_0, S_01, S_011, S_0110
module det0110_moore (
    input  clk,
    input  reset,
    input  din,
    output z
);
  localparam [2:0] S_IDLE = 3'd0, // seen nothing
                   S_0    = 3'd1, // seen ...0
                   S_01   = 3'd2, // seen ...01
                   S_011  = 3'd3, // seen ...011
                   S_0110 = 3'd4; // seen ...0110 (match! last 0 is also prefix of next 0110)

  reg [2:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= S_IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      S_IDLE:  next_state = din ? S_IDLE : S_0;
      S_0:     next_state = din ? S_01   : S_0;
      S_01:    next_state = din ? S_011  : S_0;
      S_011:   next_state = din ? S_IDLE : S_0110;
      S_0110:  next_state = din ? S_01   : S_0;    // overlapping: 0110 + 1 -> ...01; 0110 + 0 -> ...0
      default: next_state = S_IDLE;
    endcase
  end

  // Block 3: Moore output logic
  assign z = (state == S_0110);
endmodule
