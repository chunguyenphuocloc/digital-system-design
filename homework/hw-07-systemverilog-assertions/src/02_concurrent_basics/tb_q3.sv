// Example 02: Concurrent Assertion on req/gnt Handshake
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic clk = 0, req = 0, gnt = 0;
  int fail_cnt = 0, done_cnt = 0;
  always #5 clk = ~clk;

  function int cyc();
    return int'(($time + 5) / 10);
  endfunction

  REQ_GNT: assert property (@(posedge clk) $rose(req) |-> ##[1:3] gnt)
             else begin fail_cnt++; $display("cycle %2d: REQ_GNT FAILED (no gnt within 1..3 cycles)", cyc()); end

  C_REQ_GNT: cover property (@(posedge clk) $rose(req) ##[1:3] gnt)
               begin done_cnt++; $display("cycle %2d: handshake completed (cover)", cyc()); end

  NO_GNT_WITHOUT_REQ: assert property (@(posedge clk) gnt |-> req)
                        else begin fail_cnt++; $display("cycle %2d: NO_GNT_WITHOUT_REQ FAILED (gnt without req)", cyc()); end

  task automatic handshake(int wait_cycles);
    @(negedge clk) req = 1;
    $display("cycle %2d: req rises (gnt after %0d cycles)", cyc() + 1, wait_cycles);
    repeat (wait_cycles) @(negedge clk);
    gnt = 1;
    @(negedge clk) begin req = 0; gnt = 0; end
    repeat (2) @(negedge clk);
  endtask

  initial begin
    $display("=== Example 02: Concurrent Basics (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    @(negedge clk);
    handshake(1);   // rises at cycle 2, gnt at cycle 3 -> PASS
    handshake(3);   // rises at cycle 7, gnt at cycle 10 -> PASS
    handshake(5);
    @(negedge clk) begin req = 0; gnt = 1; end
    @(negedge clk) gnt = 0;   // rises at cycle 14, gnt at cycle 19 -> FAILS at cycle 17!
    repeat (2) @(negedge clk);
    $display("SUMMARY: covers=%0d failures=%0d", done_cnt, fail_cnt);
    $finish;
  end
endmodule
