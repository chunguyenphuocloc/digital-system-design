// Example 10: valid/ready Protocol Assertions inside an Interface
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
interface stream_if (input logic clk, input logic rst_n);
  logic       valid, ready;
  logic [7:0] data;
  int         stalls = 0;

  property p_valid_hold;  valid && !ready |=> valid;         endproperty
  property p_data_stable; valid && !ready |=> $stable(data); endproperty
  property p_no_x;        valid |-> !$isunknown(data);       endproperty
  property p_bounded;     $rose(valid) |-> ##[0:8] ready;    endproperty

  A_HOLD   : assert property (@(posedge clk) disable iff (!rst_n) p_valid_hold)
               else $error("A_HOLD: valid dropped before ready");
  A_STABLE : assert property (@(posedge clk) disable iff (!rst_n) p_data_stable)
               else $error("A_STABLE: data changed while waiting (data=%02h)", data);
  A_NOX    : assert property (@(posedge clk) disable iff (!rst_n) p_no_x)
               else $error("A_NOX: X on data while valid");
  A_BOUND  : assert property (@(posedge clk) disable iff (!rst_n) p_bounded)
               else $error("A_BOUND: no ready within 8 cycles");
  C_STALL  : cover  property (@(posedge clk) disable iff (!rst_n) (valid && !ready)[*3] ##1 ready)
               stalls++;
endinterface

module tb;
  logic clk = 0, rst_n = 0;
  always #5 clk = ~clk;

  stream_if sif (clk, rst_n);

  int  rx_cnt = 0;
  int  busy_cnt = 0;
  bit  bad_mode = 0;

  // Sink: random ready, never more than 4 busy cycles in a row
  always @(negedge clk) begin
    if (!rst_n) begin
      sif.ready = 1'b0;
      busy_cnt  = 0;
    end else begin
      if (busy_cnt >= 4) begin
        sif.ready = 1'b1;
        busy_cnt  = 0;
      end else begin
        sif.ready = ($urandom() % 3 == 0);
        if (sif.ready) busy_cnt = 0;
        else           busy_cnt++;
      end
    end
  end

  always @(posedge clk) if (rst_n && sif.valid && sif.ready) rx_cnt++;

  initial begin
    bad_mode = $test$plusargs("BAD");
    $display("=== Example 10: valid/ready Protocol in Interface (BAD=%0d) ===", bad_mode);
    rst_n = 0; sif.valid = 0; sif.data = 8'h00;
    repeat (2) @(negedge clk);
    rst_n = 1;

    for (int t = 1; t <= 12; t++) begin
      @(negedge clk);
      sif.valid = 1'b1;
      sif.data  = 8'(8'h10 + t);
      // Wait for handshake; in +BAD mode inject two protocol violations
      if (bad_mode && t == 5) begin
        // Wait until a stalled cycle, then illegally change data before ready!
        @(posedge clk);
        while (sif.ready) @(posedge clk);
        @(negedge clk);
        sif.data = 8'hEE; // VIOLATION of A_STABLE
        @(posedge clk);
        while (!sif.ready) @(posedge clk);
      end else if (bad_mode && t == 8) begin
        // Force valid=1 on a stalled cycle (ready=0), then illegally drop valid!
        @(negedge clk);
        while (sif.ready) @(negedge clk);
        sif.valid = 1'b1; sif.data = 8'h88;
        @(posedge clk); // sampled: valid=1, ready=0
        @(negedge clk);
        sif.valid = 1'b0; // VIOLATION of A_HOLD -> transfer 8 lost!
        @(posedge clk);
      end else begin
        @(posedge clk);
        while (!sif.ready) @(posedge clk);
      end
    end
    @(negedge clk) sif.valid = 1'b0;
    repeat (3) @(negedge clk);
    $display("SUMMARY: sent=12 received=%0d C_STALL=%0d", rx_cnt, sif.stalls);
    $finish;
  end
endmodule
