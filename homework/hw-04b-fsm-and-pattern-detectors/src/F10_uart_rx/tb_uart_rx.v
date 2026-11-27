`timescale 1ns/1ps
// Self-checking testbench for uart_rx (CPB = 16):
// Tests 22 good bytes, one 2-clock start glitch, and one frame with a bad stop bit (0).
module tb_uart_rx;
  localparam integer CPB = 16;
  reg        clk, reset, rx;
  wire [7:0] dout;
  wire       valid, ferr;

  uart_rx #(.CPB(CPB)) dut (
      .clk(clk), .reset(reset), .rx(rx),
      .dout(dout), .valid(valid), .ferr(ferr)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer i, valid_cnt, ferr_cnt, errors;
  reg [7:0] last_rx_byte;
  reg [7:0] test_vec [0:21];

  always @(posedge clk) if (!reset) begin
    if (valid) begin
      valid_cnt    = valid_cnt + 1;
      last_rx_byte = dout;
    end
    if (ferr) begin
      ferr_cnt = ferr_cnt + 1;
    end
  end

  task send_frame(input [7:0] b, input stop_bit);
    integer k;
    begin
      // Start bit (0)
      rx = 1'b0;
      repeat (CPB) @(posedge clk);
      // 8 data bits LSB first
      for (k = 0; k < 8; k = k + 1) begin
        rx = b[k];
        repeat (CPB) @(posedge clk);
      end
      // Stop bit
      rx = stop_bit;
      repeat (CPB) @(posedge clk);
      // Inter-frame idle (1)
      rx = 1'b1;
      repeat (4) @(posedge clk);
    end
  endtask

  initial begin
    errors = 0; valid_cnt = 0; ferr_cnt = 0; last_rx_byte = 8'h00;
    for (i = 0; i < 22; i = i + 1)
      test_vec[i] = (8'h30 + i * 8'h07) ^ 8'h5A;

    reset = 1; rx = 1'b1;
    repeat (4) @(posedge clk);
    #1; reset = 0;
    repeat (4) @(posedge clk);

    // 1. Send a 2-clock low glitch on rx (must be ignored!)
    $display("  Injecting 2-clock low glitch on rx (CPB/2 = 8 clocks)...");
    rx = 1'b0;
    repeat (2) @(posedge clk);
    rx = 1'b1;
    repeat (20) @(posedge clk);
    if (valid_cnt != 0 || ferr_cnt != 0 || dut.state != 2'd0) begin
      $display("ERROR: 2-clock glitch was not rejected!");
      errors = errors + 1;
    end else begin
      $display("  2-clock glitch rejected cleanly (state returned to IDLE, valid_cnt=0).");
    end

    // 2. Send 22 good 8N1 bytes
    for (i = 0; i < 22; i = i + 1) begin
      send_frame(test_vec[i], 1'b1);
      if (last_rx_byte !== test_vec[i] || valid_cnt != (i + 1)) begin
        $display("ERROR byte #%0d: got 0x%02h, expected 0x%02h", i, last_rx_byte, test_vec[i]);
        errors = errors + 1;
      end
    end
    $display("  All 22 good frames received accurately (valid_cnt = %0d, ferr_cnt = %0d).", valid_cnt, ferr_cnt);

    // 3. Send 1 frame with a bad stop bit (stop_bit = 0)
    $display("  Injecting corrupt frame (byte=0xA5, stop_bit=0)...");
    send_frame(8'hA5, 1'b0);
    if (ferr_cnt != 1 || valid_cnt != 22) begin
      $display("ERROR framing error check: ferr_cnt=%0d (exp 1), valid_cnt=%0d (exp 22)", ferr_cnt, valid_cnt);
      errors = errors + 1;
    end else begin
      $display("  Bad stop-bit frame flagged ferr=1 without asserting valid (ferr_cnt=1, valid_cnt=22).");
    end

    if (errors == 0)
      $display("F10 tb_uart_rx: 22 good bytes + 2-clk glitch + bad stop bit verified, 0 errors -> *** PASS ***");
    else
      $display("F10 tb_uart_rx: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
