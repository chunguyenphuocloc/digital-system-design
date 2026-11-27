`timescale 1ns/1ps
// F04: 5-state Moore FSM converted from eq_mealy by splitting L0 and L1
// according to incoming arrow output values (0 vs 1).
module eq_moore (
    input  clk,
    input  reset,
    input  din,
    output z
);
  localparam [2:0] START  = 3'd0, // No bit received yet (z = 0)
                   L0_NEQ = 3'd1, // Last bit 0, differed from previous (z = 0)
                   L0_EQ  = 3'd2, // Last bit 0, equal to previous 0   (z = 1)
                   L1_NEQ = 3'd3, // Last bit 1, differed from previous (z = 0)
                   L1_EQ  = 3'd4; // Last bit 1, equal to previous 1   (z = 1)

  reg [2:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= START;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      START:   next_state = din ? L1_NEQ : L0_NEQ;
      L0_NEQ:  next_state = din ? L1_NEQ : L0_EQ;
      L0_EQ:   next_state = din ? L1_NEQ : L0_EQ;
      L1_NEQ:  next_state = din ? L1_EQ  : L0_NEQ;
      L1_EQ:   next_state = din ? L1_EQ  : L0_NEQ;
      default: next_state = START;
    endcase
  end

  // Block 3: Moore output logic (depends ONLY on state)
  assign z = (state == L0_EQ) || (state == L1_EQ);
endmodule
