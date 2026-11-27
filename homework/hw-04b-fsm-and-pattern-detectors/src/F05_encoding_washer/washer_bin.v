`timescale 1ns/1ps
// F05: Washing-machine controller with 3-bit BINARY state encoding
// States: IDLE -> FILL (until full) -> WASH (until tdone) -> DRAIN (until empty) -> SPIN (until tdone) -> IDLE
module washer_bin (
    input  clk,
    input  reset,
    input  start,
    input  full,
    input  tdone,
    input  empty,
    output valve_in,
    output motor,
    output valve_out,
    output spin,
    output tstart
);
  localparam [2:0] IDLE  = 3'd0,
                   FILL  = 3'd1,
                   WASH  = 3'd2,
                   DRAIN = 3'd3,
                   SPIN  = 3'd4;

  reg [2:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      IDLE:    next_state = start ? FILL  : IDLE;
      FILL:    next_state = full  ? WASH  : FILL;
      WASH:    next_state = tdone ? DRAIN : WASH;
      DRAIN:   next_state = empty ? SPIN  : DRAIN;
      SPIN:    next_state = tdone ? IDLE  : SPIN;
      default: next_state = IDLE;
    endcase
  end

  // Block 3: Outputs (4 Moore outputs + 1 Mealy output tstart)
  assign valve_in  = (state == FILL);
  assign motor     = (state == WASH)  || (state == SPIN);
  assign valve_out = (state == DRAIN) || (state == SPIN);
  assign spin      = (state == SPIN);
  assign tstart    = ((state == FILL) && full) || ((state == DRAIN) && empty);
endmodule
