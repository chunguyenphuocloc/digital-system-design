`timescale 1ns/1ps
// F09: Car-park gate controller + counter with two light beams (a: outside, b: inside)
// Entering: 00 -> 10 -> 11 -> 01 -> 00 (enter = 1 on last arrow)
// Exiting : 00 -> 01 -> 11 -> 10 -> 00 (leave = 1 on last arrow)
// Turn-backs at any stage return safely to IDLE without pulsing enter or leave.
module car_park #(
    parameter integer CAP = 8
)(
    input            clk,
    input            reset,
    input            a,
    input            b,
    output reg       enter,
    output reg       leave,
    output reg [3:0] count,
    output           full
);
  localparam [2:0] IDLE   = 3'd0, // ab = 00
                   IN_10  = 3'd1, // entering step 1: ab = 10
                   IN_11  = 3'd2, // entering step 2: ab = 11
                   IN_01  = 3'd3, // entering step 3: ab = 01
                   OUT_01 = 3'd4, // exiting  step 1: ab = 01
                   OUT_11 = 3'd5, // exiting  step 2: ab = 11
                   OUT_10 = 3'd6; // exiting  step 3: ab = 10

  reg [2:0] state, next_state;
  wire [1:0] ab = {a, b};

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic (handles holds and turn-backs at every position)
  always @(*) begin
    next_state = state;
    case (state)
      IDLE: begin
        case (ab)
          2'b10:   next_state = IN_10;
          2'b01:   next_state = OUT_01;
          default: next_state = IDLE;
        endcase
      end
      IN_10: begin
        case (ab)
          2'b10:   next_state = IN_10;  // hold
          2'b11:   next_state = IN_11;  // advance inward
          2'b00:   next_state = IDLE;   // backed out immediately
          default: next_state = IDLE;
        endcase
      end
      IN_11: begin
        case (ab)
          2'b11:   next_state = IN_11;  // hold
          2'b01:   next_state = IN_01;  // advance inward
          2'b10:   next_state = IN_10;  // reversed toward outside
          default: next_state = IDLE;
        endcase
      end
      IN_01: begin
        case (ab)
          2'b01:   next_state = IN_01;  // hold
          2'b00:   next_state = IDLE;   // completed entry -> enter = 1
          2'b11:   next_state = IN_11;  // reversed back into middle
          default: next_state = IDLE;
        endcase
      end
      OUT_01: begin
        case (ab)
          2'b01:   next_state = OUT_01; // hold
          2'b11:   next_state = OUT_11; // advance outward
          2'b00:   next_state = IDLE;   // backed into lot
          default: next_state = IDLE;
        endcase
      end
      OUT_11: begin
        case (ab)
          2'b11:   next_state = OUT_11; // hold
          2'b10:   next_state = OUT_10; // advance outward
          2'b01:   next_state = OUT_01; // reversed back toward lot
          default: next_state = IDLE;
        endcase
      end
      OUT_10: begin
        case (ab)
          2'b10:   next_state = OUT_10; // hold
          2'b00:   next_state = IDLE;   // completed exit -> leave = 1
          2'b11:   next_state = OUT_11; // reversed back into middle
          default: next_state = IDLE;
        endcase
      end
      default: next_state = IDLE;
    endcase
  end

  // Block 3: Mealy outputs enter and leave on the final transition to ab == 00
  always @(*) begin
    enter = (state == IN_01)  && (ab == 2'b00);
    leave = (state == OUT_10) && (ab == 2'b00);
  end

  // Datapath: saturating car counter 0 .. CAP
  always @(posedge clk) begin
    if (reset) begin
      count <= 4'd0;
    end else if (enter && (count < CAP)) begin
      count <= count + 4'd1;
    end else if (leave && (count > 0)) begin
      count <= count - 4'd1;
    end
  end

  assign full = (count == CAP);
endmodule
