`timescale 1ns/1ps
// F05: Washing-machine controller with 5-bit ONE-HOT state encoding
module washer_onehot (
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
  localparam [4:0] IDLE  = 5'b00001,
                   FILL  = 5'b00010,
                   WASH  = 5'b00100,
                   DRAIN = 5'b01000,
                   SPIN  = 5'b10000;

  reg [4:0] state, next_state;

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
      default: next_state = IDLE; // recovery if multiple or zero bits set
    endcase
  end

  // Block 3: Outputs (each Moore output is a single state bit or 2-input OR!)
  assign valve_in  = state[1];              // FILL
  assign motor     = state[2] | state[4];   // WASH or SPIN
  assign valve_out = state[3] | state[4];   // DRAIN or SPIN
  assign spin      = state[4];              // SPIN
  assign tstart    = (state[1] & full) | (state[3] & empty);
endmodule
