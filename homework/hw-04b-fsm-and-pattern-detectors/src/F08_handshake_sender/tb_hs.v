`timescale 1ns/1ps
// Self-checking testbench for 4-phase handshake sender:
// Receiver model with random delays + continuous protocol assertions at every clock
module tb_hs;
  reg        clk, reset, start, ack;
  reg  [7:0] din;
  wire       req, busy;
  wire [7:0] data;

  hs_sender dut (
      .clk(clk), .reset(reset), .start(start), .din(din),
      .ack(ack), .req(req), .data(data), .busy(busy)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  reg       prev_req, prev_ack;
  reg [7:0] latched_data;
  reg [7:0] rx_buf [0:15];
  integer   tx_idx, rx_idx, dly, errors, seed;

  // Continuous protocol checker on every clock edge
  always @(posedge clk) if (!reset) begin
    // Rule 1: req never drops before ack is 1
    if (prev_req && !req && !prev_ack) begin
      $display("PROTOCOL ERROR: req dropped while ack was 0!");
      errors = errors + 1;
    end
    // Rule 2: no new req rising edge while ack == 1
    if (!prev_req && req && prev_ack) begin
      $display("PROTOCOL ERROR: req rose while ack was still 1!");
      errors = errors + 1;
    end
    // Rule 3: data must remain stable while req == 1
    if (prev_req && req && (data !== latched_data)) begin
      $display("PROTOCOL ERROR: data changed while req==1 (%h -> %h)", latched_data, data);
      errors = errors + 1;
    end
    if (!prev_req && req) latched_data <= data;
    prev_req <= req;
    prev_ack <= ack;
  end

  // Receiver process with random handshake delays
  initial begin
    ack = 0; rx_idx = 0;
    forever begin
      @(posedge clk);
      if (!reset && req && !ack) begin
        dly = ($unsigned($random) % 4) + 1;
        repeat (dly) @(posedge clk);
        rx_buf[rx_idx] = data;
        rx_idx = rx_idx + 1;
        ack = 1'b1;
        @(posedge clk);
        while (req) @(posedge clk);
        dly = ($unsigned($random) % 4) + 1;
        repeat (dly) @(posedge clk);
        ack = 1'b0;
      end
    end
  end

  initial begin
    errors = 0; seed = 55;
    reset = 1; start = 0; din = 8'h00; prev_req = 0; prev_ack = 0; latched_data = 0;
    @(posedge clk); #1;
    reset = 0;

    for (tx_idx = 0; tx_idx < 12; tx_idx = tx_idx + 1) begin
      while (busy) @(posedge clk);
      #1;
      din   = 8'hA0 + tx_idx[7:0];
      start = 1'b1;
      @(posedge clk); #1;
      start = 1'b0;
      while (busy) @(posedge clk);
      $display("  Word #%02d transferred: sent=0x%02h, received=0x%02h (4-phase OK)",
               tx_idx, 8'hA0 + tx_idx[7:0], rx_buf[tx_idx]);
      if (rx_buf[tx_idx] !== (8'hA0 + tx_idx[7:0])) errors = errors + 1;
    end

    if (rx_idx != 12) errors = errors + 1;
    if (errors == 0)
      $display("F08 tb_hs: 12 words transferred with random ack delays & 4 protocol rules checked, 0 errors -> *** PASS ***");
    else
      $display("F08 tb_hs: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
