`timescale 1ns/1ps
// F07: Button-controlled LED mode FSM + Datapath timer counter
// Modes: OFF -> SLOW -> FAST -> ON -> OFF
module blink_modes #(
    parameter integer SLOW_T = 8,
    parameter integer FAST_T = 2
)(
    input      clk,
    input      reset,
    input      btn,
    output reg led
);
  localparam [1:0] M_OFF  = 2'd0,
                   M_SLOW = 2'd1,
                   M_FAST = 2'd2,
                   M_ON   = 2'd3;

  reg [1:0] state, next_state;
  reg [31:0] cnt;
  reg        blink_ff;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= M_OFF;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    if (!btn) begin
      next_state = state;
    end else begin
      case (state)
        M_OFF:   next_state = M_SLOW;
        M_SLOW:  next_state = M_FAST;
        M_FAST:  next_state = M_ON;
        M_ON:    next_state = M_OFF;
        default: next_state = M_OFF;
      endcase
    end
  end

  // Datapath: programmable half-period counter and toggle flip-flop
  wire [31:0] limit = (state == M_SLOW) ? (SLOW_T - 1) : (FAST_T - 1);

  always @(posedge clk) begin
    if (reset || btn || (state == M_OFF) || (state == M_ON)) begin
      cnt      <= 32'd0;
      blink_ff <= 1'b0;
    end else if (cnt >= limit) begin
      cnt      <= 32'd0;
      blink_ff <= ~blink_ff;
    end else begin
      cnt      <= cnt + 32'd1;
    end
  end

  // Block 3: Output logic
  always @(*) begin
    case (state)
      M_OFF:   led = 1'b0;
      M_SLOW:  led = blink_ff;
      M_FAST:  led = blink_ff;
      M_ON:    led = 1'b1;
      default: led = 1'b0;
    endcase
  end
endmodule
