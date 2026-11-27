`timescale 1ns/1ps
// F10: UART 8N1 Receiver with mid-bit sampling, start-bit glitch rejection, and framing error (ferr)
module uart_rx #(
    parameter integer CPB = 16 // Clocks Per Bit
)(
    input            clk,
    input            reset,
    input            rx,
    output reg [7:0] dout,
    output reg       valid,
    output reg       ferr
);
  localparam [1:0] IDLE  = 2'd0,
                   START = 2'd1,
                   DATA  = 2'd2,
                   STOP  = 2'd3;

  localparam integer HALF_CPB = (CPB / 2) - 1;
  localparam integer FULL_CPB = CPB - 1;

  reg [1:0]  state, next_state;
  reg [15:0] cnt;
  reg [2:0]  bit_idx;
  reg [7:0]  shreg;

  // Block 1: State register
  always @(posedge clk) begin
    if (reset) state <= IDLE;
    else       state <= next_state;
  end

  // Block 2: Next-state logic
  always @(*) begin
    next_state = state;
    case (state)
      IDLE: begin
        if (rx == 1'b0) next_state = START;
      end
      START: begin
        if (rx == 1'b1) begin
          next_state = IDLE; // glitch shorter than CPB/2 rejected!
        end else if (cnt == HALF_CPB[15:0]) begin
          next_state = DATA;
        end
      end
      DATA: begin
        if ((cnt == FULL_CPB[15:0]) && (bit_idx == 3'd7))
          next_state = STOP;
      end
      STOP: begin
        if (cnt == FULL_CPB[15:0])
          next_state = IDLE;
      end
      default: next_state = IDLE;
    endcase
  end

  // Block 3: Datapath counters, shift register, and 1-clock pulse outputs (valid, ferr)
  always @(posedge clk) begin
    if (reset) begin
      cnt     <= 16'd0;
      bit_idx <= 3'd0;
      shreg   <= 8'd0;
      dout    <= 8'd0;
      valid   <= 1'b0;
      ferr    <= 1'b0;
    end else begin
      valid <= 1'b0;
      ferr  <= 1'b0;
      case (state)
        IDLE: begin
          cnt     <= 16'd0;
          bit_idx <= 3'd0;
        end
        START: begin
          if (rx == 1'b1) begin
            cnt <= 16'd0;
          end else if (cnt == HALF_CPB[15:0]) begin
            cnt <= 16'd0;
          end else begin
            cnt <= cnt + 16'd1;
          end
        end
        DATA: begin
          if (cnt == FULL_CPB[15:0]) begin
            cnt            <= 16'd0;
            shreg[bit_idx] <= rx;
            bit_idx        <= bit_idx + 3'd1;
          end else begin
            cnt <= cnt + 16'd1;
          end
        end
        STOP: begin
          if (cnt == FULL_CPB[15:0]) begin
            cnt <= 16'd0;
            if (rx == 1'b1) begin
              dout  <= shreg;
              valid <= 1'b1;
            end else begin
              ferr  <= 1'b1;
            end
          end else begin
            cnt <= cnt + 16'd1;
          end
        end
      endcase
    end
  end
endmodule
