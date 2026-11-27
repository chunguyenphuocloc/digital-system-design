`timescale 1ns/1ps
// F02: 2-bit Gray-code up/down counter as a 3-block Moore FSM
// State encoding equals the Gray output itself: assign q = state;
module gray2 (
    input            clk,
    input            reset,
    input            en,
    input            up,
    output     [1:0] q
);
  localparam [1:0] G0 = 2'b00,
                   G1 = 2'b01,
                   G2 = 2'b11,
                   G3 = 2'b10;

  reg [1:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= G0;
    else       state <= next_state;
  end

  // Block 2: Next-state combinational logic
  always @(*) begin
    if (!en) begin
      next_state = state;
    end else begin
      case (state)
        G0:      next_state = up ? G1 : G3;
        G1:      next_state = up ? G2 : G0;
        G2:      next_state = up ? G3 : G1;
        G3:      next_state = up ? G0 : G2;
        default: next_state = G0;
      endcase
    end
  end

  // Block 3: Moore output logic (no gates required)
  assign q = state;
endmodule
