`timescale 1ns/1ps
// ============================================================================
//  hw4b_f07_top_de10: Homework 4B Exercise F07 on Terasic DE10-Standard
//  - CLOCK_50 : 50 MHz system clock
//  - KEY[1]   : Active-low system reset (resets to Mode 0 = OFF)
//  - KEY[0]   : Active-low mode button (debounced 1-clock pulse via btn_step)
//               Cycles: 00 (OFF) -> 01 (SLOW: 1 Hz) -> 02 (FAST: 5 Hz) -> 03 (ON) -> 00
//  - LEDR[0]  : Output LED of blink_modes (SLOW_T = 25,000,000, FAST_T = 5,000,000)
//  - LEDR[9:8]: Current mode state[1:0]
//  - HEX5..4  : Current mode state (00=OFF, 01=SLOW, 02=FAST, 03=ON)
//  - HEX3..0  : Current LED output value (0000 or 0001)
// ============================================================================
module btn_step (
    input  clk,
    input  rst_n,
    input  key_n,
    output pulse
);
  reg [19:0] cnt;
  reg [1:0]  sync;
  reg        stable, prev;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sync   <= 2'b11;
      cnt    <= 20'd0;
      stable <= 1'b0;
      prev   <= 1'b0;
    end else begin
      sync <= {sync[0], key_n};
      if ((~sync[1]) == stable) begin
        cnt <= 20'd0;
      end else if (cnt == 20'd250_000) begin // 5 ms debounce at 50 MHz
        stable <= ~sync[1];
        cnt    <= 20'd0;
      end else begin
        cnt <= cnt + 20'd1;
      end
      prev <= stable;
    end
  end

  assign pulse = stable & ~prev;
endmodule

module hex7seg_f07 (
    input  [3:0] hex,
    output reg [6:0] seg
);
  always @(*)
    case (hex)
      4'h0: seg = 7'b1000000;
      4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;
      4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;
      4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;
      4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;
      4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;
      4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;
      4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;
      4'hF: seg = 7'b0001110;
    endcase
endmodule

module hw4b_f07_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire clk = CLOCK_50;

  reg [1:0] rsync;
  always @(posedge clk or negedge KEY[1])
    if (!KEY[1]) rsync <= 2'b11;
    else         rsync <= {rsync[0], 1'b0};
  wire reset = rsync[1];

  wire btn_pulse;
  btn_step u_btn (.clk(clk), .rst_n(~reset), .key_n(KEY[0]), .pulse(btn_pulse));

  wire led_out;
  blink_modes #(
      .SLOW_T(25_000_000), // 1 Hz blink (0.5 s half-period at 50 MHz)
      .FAST_T(5_000_000)   // 5 Hz blink (0.1 s half-period at 50 MHz)
  ) u_dut (
      .clk(clk),
      .reset(reset),
      .btn(btn_pulse),
      .led(led_out)
  );

  // Track mode index (0..3) in lockstep for 7-segment display
  reg [1:0] mode_disp;
  always @(posedge clk) begin
    if (reset) mode_disp <= 2'd0;
    else if (btn_pulse) mode_disp <= mode_disp + 2'd1;
  end

  assign LEDR = {mode_disp, 7'b0, led_out};

  hex7seg_f07 h5 (.hex(4'h0),                 .seg(HEX5));
  hex7seg_f07 h4 (.hex({2'b00, mode_disp}),   .seg(HEX4));
  hex7seg_f07 h3 (.hex(4'h0),                 .seg(HEX3));
  hex7seg_f07 h2 (.hex(4'h0),                 .seg(HEX2));
  hex7seg_f07 h1 (.hex(4'h0),                 .seg(HEX1));
  hex7seg_f07 h0 (.hex({3'b000, led_out}),    .seg(HEX0));
endmodule
