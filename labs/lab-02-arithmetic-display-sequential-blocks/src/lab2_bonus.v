// ============================================================================
//  DSD Lab 2 - Bonus Additional Exercise : PWM LED Dimmer
//  Board : Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================
//  An 8-bit counter running on 50 MHz clock and a comparator LEDR = (cnt < SW[7:0])
//  give a pulse-width-modulated output: the brightness of the LEDs follows the
//  switches SW[7:0] without flicker (f_pwm = 50 MHz / 256 = 195.3 kHz).
//  HEX1..HEX0 display the 8-bit duty cycle in hex.
// default 4-digit hex display parameter
// ============================================================================
module lab2_bonus #(parameter [15:0] STUDENT_ID = 16'h2468) // 
  (input         CLOCK_50,
   input  [3:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [8:0]  LEDG,
   output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  reg [7:0] cnt;
  wire rst_n = KEY[3];

  always @(posedge CLOCK_50 or negedge rst_n) begin
    if (!rst_n)
      cnt <= 8'd0;
    else
      cnt <= cnt + 1'b1;
  end

  // PWM generation: duty cycle determined by SW[7:0]
  wire pwm_pulse = (cnt < SW[7:0]);
  assign LEDR = {18{pwm_pulse}};
  assign LEDG = {8'b0, (SW[7:0] != 8'd0)};

  // Display duty cycle on HEX1..HEX0
  hex7seg h0 (.hex(SW[3:0]),            .seg(HEX0));
  hex7seg h1 (.hex(SW[7:4]),            .seg(HEX1));
  assign HEX2 = 7'h7F;
  assign HEX3 = 7'h7F;

  // Student ID on HEX7..HEX4
  hex7seg h4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));
endmodule
