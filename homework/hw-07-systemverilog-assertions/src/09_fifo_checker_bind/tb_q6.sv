// Example 09 TB: FIFO + bind Checker + Data Scoreboard
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  localparam int DEPTH = 4;
  logic       clk = 0, rst_n = 0, wr_en = 0, rd_en = 0, full, empty;
  logic [7:0] din = 0, dout;
  logic [2:0] count;

  always #5 clk = ~clk;
  fifo #(.DEPTH(DEPTH)) dut (.*);

  bind fifo fifo_order_sva u_order (.clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en), .full(full), .empty(empty), .din(din), .dout(dout));
  bind fifo fifo_sva #(.DEPTH(DEPTH)) u_sva (
    .clk(clk), .rst_n(rst_n), .wr_en(wr_en), .rd_en(rd_en),
    .full(full), .empty(empty), .count(count)
  );

  // Queue scoreboard for end-to-end data checking
  logic [7:0] q[$];
  int sb_errs = 0, n_wr = 0, n_rd = 0;

  always @(posedge clk) if (rst_n) begin
    bit wr_ok, rd_ok;
    wr_ok = wr_en && !full;
    rd_ok = rd_en && !empty;
    if (rd_ok) begin
      logic [7:0] exp_d;
      n_rd++;
      if (q.size() == 0) begin
        sb_errs++;
        if (sb_errs <= 5) $display("  [t=%0t] SCOREBOARD DATA ERR: read on empty model, DUT dout=%02h", $time, dout);
      end else begin
        exp_d = q.pop_front();
        if (dout !== exp_d) begin
          sb_errs++;
          if (sb_errs <= 5) $display("  [t=%0t] SCOREBOARD DATA ERR: DUT dout=%02h expected %02h", $time, dout, exp_d);
        end
      end
    end
    if (wr_ok) begin
      q.push_back(din);
      n_wr++;
    end
  end

  initial begin
    $display("=== Example 09: FIFO Checker via bind (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    rst_n = 0; wr_en = 0; rd_en = 0; din = 0;
    repeat (2) @(negedge clk);
    rst_n = 1;
    // Q5 directed fast-fill burst: 4 writes from empty -> full
    repeat (4) begin @(negedge clk); wr_en = 1; rd_en = 0; din = 8'($urandom()); end
    // 300 random cycles (55% write, 45% read)
    for (int i = 0; i < 300; i++) begin
      @(negedge clk);
      wr_en = (($urandom() % 100) < 55);
      rd_en = (($urandom() % 100) < 45);
      din   = 8'($urandom());
    end
    // Drain
    wr_en = 0; rd_en = 1;
    repeat (10) @(negedge clk);
    rd_en = 0;
    repeat (2) @(negedge clk);
    $display("SCOREBOARD: writes=%0d reads=%0d data_errs=%0d", n_wr, n_rd, sb_errs);
    $finish;
  end
endmodule
