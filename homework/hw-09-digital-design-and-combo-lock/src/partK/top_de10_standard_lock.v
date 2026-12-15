`timescale 1ns/1ps
// Part K: Terasic DE10-Standard Top-Level Wrapper (Cyclone V 5CSXFC6D6F31C6, 50 MHz)
//   KEY[0] = async reset (active low), KEY[1] = confirm digit / re-lock (active low)
//   SW[3:0] = BCD digit (0..9)
//   HEX3..HEX0 = entered digits / "0PEn" / "Er-N", LEDR = OPEN / err_cnt / blinking ALARM
module top_de10_standard_lock #(
    parameter [15:0] SECRET = 16'h2026
) (
    input        CLOCK_50,
    input  [1:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
    wire        reset = ~KEY[0];
    wire        enter_pulse;
    wire [15:0] disp_codes;
    wire [1:0]  err_cnt;
    wire        is_open, is_alarm;

    // 2 Hz blink clock-enable from 50 MHz (25,000,000 cycles = 0.5 s)
    reg [24:0] blink_cnt;
    wire       blink_en = (blink_cnt == 25'd24_999_999);
    always @(posedge CLOCK_50 or posedge reset) begin
        if (reset)         blink_cnt <= 25'd0;
        else if (blink_en) blink_cnt <= 25'd0;
        else               blink_cnt <= blink_cnt + 25'd1;
    end

    debounce_pulse #(19) u_db (
        .clk(CLOCK_50), .reset(reset), .btn_in(~KEY[1]), .pulse(enter_pulse)
    );

    combo_lock #(.SECRET(SECRET)) u_core (
        .clk(CLOCK_50), .reset(reset),
        .digit_sw(SW[3:0]), .enter_pulse(enter_pulse), .blink_en(blink_en),
        .disp_codes(disp_codes), .leds(LEDR),
        .err_cnt_out(err_cnt), .is_open(is_open), .is_alarm(is_alarm)
    );

    hex7seg_lock h0 (disp_codes[3:0],   HEX0);
    hex7seg_lock h1 (disp_codes[7:4],   HEX1);
    hex7seg_lock h2 (disp_codes[11:8],  HEX2);
    hex7seg_lock h3 (disp_codes[15:12], HEX3);
    assign HEX4 = 7'b1111111;
    assign HEX5 = 7'b1111111;
endmodule
