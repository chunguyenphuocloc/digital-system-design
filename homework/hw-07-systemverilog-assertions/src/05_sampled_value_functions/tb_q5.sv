// Example 05 TB: Sampled-Value Functions on One-Hot Traffic-Light FSM
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  logic       clk = 0, rst_n = 0, car = 0;
  logic [2:0] light;
  logic [3:0] timer;
  int         errs = 0;

  always #5 clk = ~clk;
  traffic_fsm dut (.*);

  default clocking cb @(posedge clk); endclocking
  default disable iff (!rst_n);

  A_ONEHOT : assert property ($onehot(light))
               else begin errs++; $error("A_ONEHOT: light=%b not one-hot", light); end
  A_KNOWN  : assert property (!$isunknown(light))
               else begin errs++; $error("A_KNOWN: light=%b has X/Z", light); end
  A_G2Y    : assert property ($fell(light[0]) |-> light[1])
               else begin errs++; $error("A_G2Y: green fell without yellow, light=%b", light); end
  A_YLEN   : assert property ($rose(light[1]) |-> light[1] ##1 light[1] ##1 !light[1])
               else begin errs++; $error("A_YLEN: yellow duration != 2 cycles, light=%b", light); end
  A_STABLE : assert property (light[2] && timer < 2 |=> $stable(light))
               else begin errs++; $error("A_STABLE: red changed early, light=%b timer=%0d", light, timer); end
  A_TIMER  : assert property ($stable(light) && $past(rst_n) |-> timer == 4'($past(timer) + 1))
               else begin errs++; $error("A_TIMER: timer=%0d past=%0d", timer, $past(timer)); end
  A_R2G    : assert property ($fell(light[2]) |-> light[0])
               else begin errs++; $error("A_R2G: red fell without green, light=%b", light); end
  A_COUNT  : assert property ($countones(light) == 1)
               else begin errs++; $error("A_COUNT: countones(light)=%0d light=%b", $countones(light), light); end

  logic [2:0] prev_light = 3'b000;
  always @(posedge clk) if (rst_n) begin
    if (light !== prev_light) begin
      $display("t=%3t ns | light=%b (R=%b Y=%b G=%b) timer=%0d", $time, light, light[2], light[1], light[0], timer);
      prev_light <= light;
    end
  end

  initial begin
    $display("=== Example 05: Sampled-Value Functions (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    rst_n = 0; car = 0;
    repeat (2) @(negedge clk);
    rst_n = 1;
    for (int i = 0; i < 40; i++) begin
      @(negedge clk);
      // deterministic + pseudo-random car (~25-35%, guaranteed car=1 during YELLOW to hit BUG)
      car = (i inside {4, 6, 14, 16, 24, 26, 34}) || (($urandom() % 4) == 0);
    end
    $display("SUMMARY: assertion errors = %0d -> %s", errs, (errs == 0) ? "PASS" : "FAIL");
    $finish;
  end
endmodule
