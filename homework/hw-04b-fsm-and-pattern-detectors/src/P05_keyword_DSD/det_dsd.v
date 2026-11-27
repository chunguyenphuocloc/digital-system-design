`timescale 1ns/1ps
// P05: Character-stream detector for keyword "DSD" with clock-enable valid
// match = 1 for one clock, one clock after the closing 'D' of every "DSD" (overlapping).
module det_dsd (
    input            clk,
    input            reset,
    input      [7:0] ch,
    input            valid,
    output reg       match
);
  localparam [1:0] IDLE   = 2'd0,
                   GOT_D  = 2'd1,
                   GOT_DS = 2'd2;

  localparam [7:0] CHAR_D = "D",
                   CHAR_S = "S";

  reg [1:0] state, next_state;

  // Block 1: State register and registered 1-clock match pulse
  always @(posedge clk) begin
    if (reset) begin
      state <= IDLE;
      match <= 1'b0;
    end else begin
      state <= next_state;
      match <= valid && (state == GOT_DS) && (ch == CHAR_D);
    end
  end

  // Block 2: Next-state logic (advances ONLY when valid == 1)
  always @(*) begin
    if (!valid) begin
      next_state = state;
    end else begin
      case (state)
        IDLE:   next_state = (ch == CHAR_D) ? GOT_D  : IDLE;
        GOT_D:  next_state = (ch == CHAR_S) ? GOT_DS :
                             (ch == CHAR_D) ? GOT_D  : IDLE;
        GOT_DS: next_state = (ch == CHAR_D) ? GOT_D  : IDLE; // closing 'D' also starts next "DSD"
        default: next_state = IDLE;
      endcase
    end
  end
endmodule
