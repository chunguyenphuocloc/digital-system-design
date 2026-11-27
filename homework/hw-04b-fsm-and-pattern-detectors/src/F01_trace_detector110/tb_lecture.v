`timescale 1ns/1ps
// Lecture 4B tester for Detector110: reports exact simulation times where w == 1
module tb_lecture;
  reg a, clk, reset;
  wire w;
  Detector110 dut (.a(a), .clk(clk), .reset(reset), .w(w));

  initial clk = 0;
  always #10 clk = ~clk; // 20 ns period (rising edges at 10, 30, 50, 70, 90, ...)

  integer match_count = 0;
  always @(posedge clk) begin
    #1;
    if (!reset && w) begin
      match_count = match_count + 1;
      $display("  [t = %0t ns] Match #%0d detected: state = s%0d, w = %b",
               $time, match_count, dut.current, w);
    end
  end

  initial begin
    reset = 1; a = 0;
    #22;       reset = 0; // released at 22 ns (before t=30 ns edge)
    // Apply 0 1 1 0 1 1 1 0 0 1 1 0 1 0 (20 ns per bit)
    a = 0; #20; // edge at 30 ns -> s0
    a = 1; #20; // edge at 50 ns -> s1
    a = 1; #20; // edge at 70 ns -> s2
    a = 0; #20; // edge at 90 ns -> s3 (w = 1 at 90..110 ns)
    a = 1; #20; // edge at 110 ns -> s1
    a = 1; #20; // edge at 130 ns -> s2
    a = 1; #20; // edge at 150 ns -> s2
    a = 0; #20; // edge at 170 ns -> s3 (w = 1 at 170..190 ns)
    a = 0; #20; // edge at 190 ns -> s0
    a = 1; #20; // edge at 210 ns -> s1
    a = 1; #20; // edge at 230 ns -> s2
    a = 0; #20; // edge at 250 ns -> s3 (w = 1 at 250..270 ns)
    a = 1; #20; // edge at 270 ns -> s1
    a = 0; #20; // edge at 290 ns -> s0
    if (match_count == 3)
      $display("F01 tb_lecture: w became 1 at t=90ns, 170ns, 250ns (3 matches) -> *** PASS ***");
    else
      $display("F01 tb_lecture: expected 3 matches, got %0d -> *** FAIL ***", match_count);
    $finish;
  end
endmodule
