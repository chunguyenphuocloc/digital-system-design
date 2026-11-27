`timescale 1ns/1ps
// P04: Variable-length pattern detector for regex 1 0 0+ 1 (1, then >= two 0s, then 1)
// 4-state Mealy FSM with overlapping (closing 1 opens the next pattern in S_1)
module det_1_00p_1 (
    input  clk,
    input  reset,
    input  din,
    output z
);
  localparam [1:0] S_IDLE = 2'd0, // no opening 1 seen yet
                   S_1    = 2'd1, // seen 1
                   S_10   = 2'd2, // seen 10 (only one 0 so far)
                   S_100P = 2'd3; // seen 100...0 (at least two 0s)

  reg [1:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= S_IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      S_IDLE:  next_state = din ? S_1 : S_IDLE;
      S_1:     next_state = din ? S_1 : S_10;
      S_10:    next_state = din ? S_1 : S_100P;
      S_100P:  next_state = din ? S_1 : S_100P; // self-loop on 0 accepts any number >= 2 of 0s; 1 overlaps to S_1
      default: next_state = S_IDLE;
    endcase
  end

  // Block 3: Mealy output logic
  assign z = (state == S_100P) && (din == 1'b1);
endmodule
