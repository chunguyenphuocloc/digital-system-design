`timescale 1ns/1ps
// Part K: Board-independent 4-digit Digital Combination Lock Core
//   - Secret code parameter (default 16'h2026 -> digits 2, 0, 2, 6)
//   - Enter 4 digits via digit_sw[3:0] + enter_pulse
//   - Match -> OPEN (open_led=1, display "0PEn"); any enter_pulse locks again
//   - Mismatch -> err_cnt++ (display "Er-N"); 3 wrong in a row -> ALARM (blinking LEDs via blink_en)
//   - Only reset exits ALARM.
module combo_lock #(
    parameter [15:0] SECRET = 16'h2026
) (
    input             clk, reset,
    input      [3:0]  digit_sw,
    input             enter_pulse,
    input             blink_en,        // single-cycle clock enable for alarm blinking
    output reg [15:0] disp_codes,      // 4 x 4-bit codes for HEX3..HEX0
    output reg [9:0]  leds,
    output     [1:0]  err_cnt_out,
    output            is_open,
    output            is_alarm
);
    localparam [2:0] S_IDLE  = 3'd0,
                     S_D1    = 3'd1,
                     S_D2    = 3'd2,
                     S_D3    = 3'd3,
                     S_CHECK = 3'd4,
                     S_OPEN  = 3'd5,
                     S_ALARM = 3'd6;

    reg [2:0]  state;
    reg [15:0] shift_code;
    reg [1:0]  err_cnt;
    reg        blink_state;
    reg        show_err;

    assign err_cnt_out = err_cnt;
    assign is_open     = (state == S_OPEN);
    assign is_alarm    = (state == S_ALARM);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state       <= S_IDLE;
            shift_code  <= 16'hAAAA; // "----"
            err_cnt     <= 2'd0;
            blink_state <= 1'b0;
            show_err    <= 1'b0;
        end else begin
            if (blink_en && state == S_ALARM)
                blink_state <= ~blink_state;

            case (state)
                S_IDLE: begin
                    if (enter_pulse) begin
                        shift_code <= {12'hAAA, digit_sw};
                        show_err   <= 1'b0;
                        state      <= S_D1;
                    end
                end
                S_D1: begin
                    if (enter_pulse) begin
                        shift_code <= {shift_code[11:0], digit_sw};
                        state      <= S_D2;
                    end
                end
                S_D2: begin
                    if (enter_pulse) begin
                        shift_code <= {shift_code[11:0], digit_sw};
                        state      <= S_D3;
                    end
                end
                S_D3: begin
                    if (enter_pulse) begin
                        shift_code <= {shift_code[11:0], digit_sw};
                        state      <= S_CHECK;
                    end
                end
                S_CHECK: begin
                    if (shift_code == SECRET) begin
                        err_cnt  <= 2'd0;
                        show_err <= 1'b0;
                        state    <= S_OPEN;
                    end else begin
                        if (err_cnt == 2'd2) begin
                            err_cnt     <= 2'd3;
                            blink_state <= 1'b1;
                            state       <= S_ALARM;
                        end else begin
                            err_cnt    <= err_cnt + 2'd1;
                            show_err   <= 1'b1;
                            shift_code <= 16'hAAAA;
                            state      <= S_IDLE;
                        end
                    end
                end
                S_OPEN: begin
                    if (enter_pulse) begin
                        shift_code <= 16'hAAAA;
                        state      <= S_IDLE;
                    end
                end
                S_ALARM: begin
                    // Stay in alarm until reset
                    state <= S_ALARM;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

    // Display & LED combinational logic
    always @(*) begin
        case (state)
            S_OPEN: begin
                disp_codes = 16'h0BCD; // "0PEn"
                leds       = 10'b0000000001; // LEDR[0] = OPEN
            end
            S_ALARM: begin
                disp_codes = {4'hC, 4'hE, 4'hA, 2'b00, err_cnt}; // "Er-3"
                leds       = blink_state ? 10'b1111111111 : 10'b0000000000;
            end
            default: begin
                if (show_err && state == S_IDLE)
                    disp_codes = {4'hC, 4'hE, 4'hA, 2'b00, err_cnt}; // "Er-1" / "Er-2"
                else
                    disp_codes = shift_code;
                leds = {err_cnt, 8'b00000000}; // LEDR[9:8] show error count
            end
        endcase
    end
endmodule
