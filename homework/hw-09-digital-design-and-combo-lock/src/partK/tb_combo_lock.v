`timescale 1ns/1ps
module tb_combo_lock;
    reg         clk, reset, enter_pulse, blink_en;
    reg  [3:0]  digit_sw;
    wire [15:0] disp_codes;
    wire [9:0]  leds;
    wire [1:0]  err_cnt;
    wire        is_open, is_alarm;
    integer     errors;

    combo_lock #(.SECRET(16'h2026)) dut (
        .clk(clk), .reset(reset), .digit_sw(digit_sw),
        .enter_pulse(enter_pulse), .blink_en(blink_en),
        .disp_codes(disp_codes), .leds(leds),
        .err_cnt_out(err_cnt), .is_open(is_open), .is_alarm(is_alarm)
    );

    always #5 clk = ~clk;

    task push_digit;
        input [3:0] d;
        begin
            @(negedge clk); digit_sw = d; enter_pulse = 1;
            @(negedge clk); enter_pulse = 0;
        end
    endtask

    task enter_code;
        input [15:0] code;
        begin
            push_digit(code[15:12]);
            push_digit(code[11:8]);
            push_digit(code[7:4]);
            push_digit(code[3:0]);
            @(negedge clk); // S_CHECK -> result
        end
    endtask

    initial begin
        $dumpfile("tb_combo_lock.vcd");
        $dumpvars(0, tb_combo_lock);
        clk = 0; reset = 1; enter_pulse = 0; blink_en = 0; digit_sw = 0; errors = 0;
        #12 reset = 0; @(posedge clk);

        // Case 1: Correct code 2026 -> OPEN
        enter_code(16'h2026);
        #1;
        if (!is_open || disp_codes !== 16'h0BCD || leds !== 10'b0000000001) begin
            $display("FAIL Case 1 (correct code): open=%b disp=%h leds=%b", is_open, disp_codes, leds);
            errors = errors + 1;
        end else $display("ok   Case 1: Correct code 2026 -> OPEN (disp=0PEn)");

        // Case 2: Re-lock on any key press
        push_digit(4'h0);
        #1;
        if (is_open) begin $display("FAIL Case 2 (re-lock)"); errors = errors + 1; end
        else $display("ok   Case 2: Key press while OPEN -> re-locked");

        // Case 3: Reset during partial entry
        push_digit(4'h2); push_digit(4'h0);
        reset = 1; @(posedge clk); reset = 0; @(posedge clk);
        enter_code(16'h2026);
        #1;
        if (!is_open) begin $display("FAIL Case 3 (reset during entry)"); errors = errors + 1; end
        else $display("ok   Case 3: Reset during entry cleanly cleared partial digits");
        push_digit(4'h0); // lock again

        // Case 4: One wrong code -> err_cnt = 1
        enter_code(16'h1234);
        #1;
        if (err_cnt !== 2'd1 || is_open || is_alarm) begin
            $display("FAIL Case 4 (1 wrong code): err=%0d", err_cnt); errors = errors + 1;
        end else $display("ok   Case 4: 1 wrong code -> err_cnt=1, disp=Er-1 (%h)", disp_codes);

        // Case 5: Three wrong codes in a row -> ALARM & blinking LEDs; only reset exits
        enter_code(16'h9999); // 2nd wrong
        enter_code(16'h0000); // 3rd wrong -> ALARM
        #1;
        if (!is_alarm || err_cnt !== 2'd3 || leds !== 10'b1111111111) begin
            $display("FAIL Case 5a (alarm entry): alarm=%b err=%0d leds=%b", is_alarm, err_cnt, leds);
            errors = errors + 1;
        end
        @(negedge clk); blink_en = 1; @(negedge clk); blink_en = 0; #1;
        if (leds !== 10'b0000000000) begin $display("FAIL Case 5b (alarm blink off)"); errors = errors + 1; end
        @(negedge clk); blink_en = 1; @(negedge clk); blink_en = 0; #1;
        if (leds !== 10'b1111111111) begin $display("FAIL Case 5c (alarm blink on)"); errors = errors + 1; end
        // Try entering secret code during alarm -> must stay in alarm!
        enter_code(16'h2026); #1;
        if (!is_alarm) begin $display("FAIL Case 5d (exited alarm without reset)"); errors = errors + 1; end
        // Reset exits alarm
        reset = 1; @(posedge clk); reset = 0; #1;
        if (is_alarm || err_cnt !== 2'd0) begin $display("FAIL Case 5e (reset exit alarm)"); errors = errors + 1; end
        else $display("ok   Case 5: 3 wrong codes -> ALARM blinking, ignored keys, reset exited cleanly");

        if (errors == 0) $display("PASS tb_combo_lock (all 5 required test scenarios verified)");
        else             $display("FAIL tb_combo_lock (%0d errors)", errors);
        $finish;
    end
endmodule
