`timescale 1ns/1ps
// P01: Overlapping 0110 detector - 4-state MEALY machine
// States: S_IDLE, S_0, S_01, S_011
module det0110_mealy (
    input  clk,
    input  reset,
    input  din,
    output z
);
  localparam [1:0] S_IDLE = 2'd0, // seen nothing
                   S_0    = 2'd1, // seen ...0
                   S_01   = 2'd2, // seen ...01
                   S_011  = 2'd3; // seen ...011

  reg [1:0] state, next_state;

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
      S_011:   next_state = din ? S_IDLE : S_0; // overlapping: closing 0 is also opening 0 of next 0110
      default: next_state = S_IDLE;
    endcase
  end

  // Block 3: Mealy output logic (asserted during S_011 when din == 0)
  assign z = (state == S_011) && (din == 1'b0);
endmodule
