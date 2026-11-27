`timescale 1ns/1ps
// F04: 3-state Mealy FSM - z = 1 when current din equals previous din
module eq_mealy (
    input  clk,
    input  reset,
    input  din,
    output reg z
);
  localparam [1:0] START = 2'd0,
                   L0    = 2'd1,
                   L1    = 2'd2;

  reg [1:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= START;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      START:   next_state = din ? L1 : L0;
      L0:      next_state = din ? L1 : L0;
      L1:      next_state = din ? L1 : L0;
      default: next_state = START;
    endcase
  end

  // Block 3: Mealy output logic (depends on state and din)
  always @(*) begin
    case (state)
      START:   z = 1'b0;
      L0:      z = (din == 1'b0);
      L1:      z = (din == 1'b1);
      default: z = 1'b0;
    endcase
  end
endmodule
