`timescale 1ns/1ps
// F08: 4-Phase req/ack Handshake Sender with registered outputs req and data
module hs_sender (
    input            clk,
    input            reset,
    input            start,
    input      [7:0] din,
    input            ack,
    output reg       req,
    output reg [7:0] data,
    output           busy
);
  localparam [1:0] IDLE  = 2'd0,
                   REQ   = 2'd1,
                   WAIT0 = 2'd2;

  reg [1:0] state, next_state;

  // Block 1: State register and registered protocol outputs (req, data)
  always @(posedge clk) begin
    if (reset) begin
      state <= IDLE;
      req   <= 1'b0;
      data  <= 8'd0;
    end else begin
      state <= next_state;
      case (state)
        IDLE: begin
          if (start) begin
            req  <= 1'b1;
            data <= din;
          end else begin
            req  <= 1'b0;
          end
        end
        REQ: begin
          if (ack) req <= 1'b0;
          else     req <= 1'b1;
        end
        WAIT0: begin
          req <= 1'b0;
        end
        default: begin
          req <= 1'b0;
        end
      endcase
    end
  end

  // Block 2: Next-state logic
  always @(*) begin
    case (state)
      IDLE:    next_state = start ? REQ   : IDLE;
      REQ:     next_state = ack   ? WAIT0 : REQ;
      WAIT0:   next_state = (!ack)? IDLE  : WAIT0;
      default: next_state = IDLE;
    endcase
  end

  // Block 3: Busy status output
  assign busy = (state != IDLE);
endmodule
