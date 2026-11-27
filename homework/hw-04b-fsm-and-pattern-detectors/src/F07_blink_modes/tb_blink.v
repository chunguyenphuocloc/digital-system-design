`timescale 1ns/1ps
// Self-checking testbench for blink_modes with SLOW_T = 8, FAST_T = 2
module tb_blink;
  reg  clk, reset, btn;
  wire led;

  blink_modes #(.SLOW_T(8), .FAST_T(2)) dut (
      .clk(clk), .reset(reset), .btn(btn), .led(led)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer i, toggles, errors;
  reg prev_led;

  task press_btn;
    begin
      btn = 1'b1;
      @(posedge clk); #1;
      btn = 1'b0;
    end
  endtask

  initial begin
    errors = 0;
    reset = 1; btn = 0;
    @(posedge clk); #1;
    reset = 0;

    // 1. Check OFF mode for 10 clocks
    for (i = 0; i < 10; i = i + 1) begin
      if (led !== 1'b0) errors = errors + 1;
      @(posedge clk); #1;
    end
    $display("  Mode OFF : led held at 0 for 10 clocks (state=%0d)", dut.state);

    // 2. Press btn -> SLOW mode (SLOW_T = 8 -> toggles every 8 clocks)
    press_btn();
    toggles = 0; prev_led = led;
    for (i = 0; i < 32; i = i + 1) begin
      @(posedge clk); #1;
      if (led !== prev_led) begin
        toggles = toggles + 1;
        prev_led = led;
      end
    end
    $display("  Mode SLOW: %0d toggles in 32 clocks (half-period = 8 clocks, exp 4 toggles)", toggles);
    if (toggles != 4) errors = errors + 1;

    // 3. Press btn -> FAST mode (FAST_T = 2 -> toggles every 2 clocks)
    press_btn();
    toggles = 0; prev_led = led;
    for (i = 0; i < 16; i = i + 1) begin
      @(posedge clk); #1;
      if (led !== prev_led) begin
        toggles = toggles + 1;
        prev_led = led;
      end
    end
    $display("  Mode FAST: %0d toggles in 16 clocks (half-period = 2 clocks, exp 8 toggles)", toggles);
    if (toggles != 8) errors = errors + 1;

    // 4. Press btn -> ON mode
    press_btn();
    for (i = 0; i < 10; i = i + 1) begin
      if (led !== 1'b1) errors = errors + 1;
      @(posedge clk); #1;
    end
    $display("  Mode ON  : led held at 1 for 10 clocks (state=%0d)", dut.state);

    // 5. Press btn -> wrap around back to OFF
    press_btn();
    if (dut.state !== 2'd0 || led !== 1'b0) errors = errors + 1;
    $display("  Mode OFF : wrapped around to OFF cleanly (state=%0d, led=%b)", dut.state, led);

    if (errors == 0)
      $display("F07 tb_blink: All 4 modes & toggle half-periods verified, 0 errors -> *** PASS ***");
    else
      $display("F07 tb_blink: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
