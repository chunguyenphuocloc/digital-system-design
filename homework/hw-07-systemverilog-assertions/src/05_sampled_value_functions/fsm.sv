// Example 05 DUT: One-Hot Traffic-Light FSM
// RED lasts 3 cycles (timer 0..2), YELLOW 2 cycles (timer 0..1),
// GREEN until car && timer >= 3.
// +define+BUG: YELLOW->RED with car enters illegal state 3'b110 (RED+YELLOW)
`timescale 1ns/1ns
module traffic_fsm (
  input  logic       clk,
  input  logic       rst_n,
  input  logic       car,
  output logic [2:0] light,
  output logic [3:0] timer
);
  typedef enum logic [2:0] {GREEN = 3'b001, YELLOW = 3'b010, RED = 3'b100} st_t;
  st_t st;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st    <= GREEN;
      timer <= 4'd0;
    end else begin
      case (st)
        GREEN: begin
          if (car && timer >= 4'd3) begin
            st    <= YELLOW;
            timer <= 4'd0;
          end else begin
            timer <= timer + 4'd1;
          end
        end
        YELLOW: begin
          if (timer == 4'd1) begin
`ifdef BUG
            if (car) st <= st_t'(3'b110);  // BUG: illegal RED + YELLOW
            else     st <= RED;
`else
            st <= RED;
`endif
            timer <= 4'd0;
          end else begin
            timer <= timer + 4'd1;
          end
        end
        RED: begin
          if (timer == 4'd2) begin
            st    <= GREEN;
            timer <= 4'd0;
          end else begin
            timer <= timer + 4'd1;
          end
        end
        default: begin
          st    <= GREEN;
          timer <= 4'd0;
        end
      endcase
    end
  end

  assign light = st; // {red, yellow, green}
endmodule
