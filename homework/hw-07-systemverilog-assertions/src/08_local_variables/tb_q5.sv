// Example 08 TB: Local Variables in Pipeline Property
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic       clk = 0, rst_n = 0, vin = 0, vout;
  logic [7:0] din = 0;
  logic [9:0] dout;
  int         sent = 0, errs = 0;

  always #5 clk = ~clk;
  pipe3 dut (.*);

  property p_data;
    logic [7:0] x;
    @(posedge clk) disable iff (!rst_n)
      (vin, x = din) |-> ##2 (vout && dout == 10'(x) * 10'd3 + 10'd1);
  endproperty

  A_DATA: assert property (p_data)
            else begin errs++; $error("t=%0t ns: pipeline output %0d wrong", $time, dout); end

  initial begin
    $display("=== Example 08: Local Variables in Pipeline (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    rst_n = 0; vin = 0; din = 0;
    repeat (2) @(negedge clk);
    rst_n = 1;
    // 30 cycles: vin = (i % 3 != 2) -> 20 transfers, din = 100 at i = 7
    for (int i = 0; i < 30; i++) begin
      @(negedge clk);
      vin = (i % 3 != 2);
      din = (i == 7) ? 8'd100 : 8'((i * 17 + 5) % 256);
      if (vin) sent++;
    end
    @(negedge clk) vin = 0;
    repeat (5) @(negedge clk);
    $display("sent %0d transfers, errors = %0d -> %s", sent, errs, (errs == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
