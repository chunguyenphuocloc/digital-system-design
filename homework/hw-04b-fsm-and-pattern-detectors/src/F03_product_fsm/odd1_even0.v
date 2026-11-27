`timescale 1ns/1ps
// F03: Product Moore FSM - z = 1 when count(1s) is ODD and count(0s) is EVEN
// State encoding: state[1] = parity of 1s (0: even, 1: odd)
//                 state[0] = parity of 0s (0: even, 1: odd)
module odd1_even0 (
    input  clk,
    input  reset,
    input  din,
    output z
);
  localparam [1:0] S_E1_E0 = 2'b00, // Even 1s, Even 0s (reset state)
                   S_E1_O0 = 2'b01, // Even 1s, Odd  0s
                   S_O1_E0 = 2'b10, // Odd  1s, Even 0s -> z = 1
                   S_O1_O0 = 2'b11; // Odd  1s, Odd  0s

  reg [1:0] state, next_state;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= S_E1_E0;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      S_E1_E0: next_state = din ? S_O1_E0 : S_E1_O0;
      S_E1_O0: next_state = din ? S_O1_O0 : S_E1_E0;
      S_O1_E0: next_state = din ? S_E1_E0 : S_O1_O0;
      S_O1_O0: next_state = din ? S_E1_O0 : S_O1_E0;
      default: next_state = S_E1_E0;
    endcase
  end

  // Block 3: Moore output logic
  assign z = (state == S_O1_E0);
endmodule
