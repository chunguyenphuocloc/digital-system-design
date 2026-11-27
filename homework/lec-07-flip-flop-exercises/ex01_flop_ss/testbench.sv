// ============================================================================
// Digital Signal Design - Lecture 7: Verilog Programming Tutorial
// Chapter 1: Flip-flops, registers and latches
// Example 1: Self-checking Testbench for Ex 1 (Slide 10 & 17)
// ============================================================================

`timescale 1ns/1ps

module tb;
  // Testbench signals
  reg  clk;
  reg  s;
  reg  d;
  wire q_gate;
  wire q_df;
  wire q_bh;

  integer mismatches;

  // Instantiate the 3 models (Slide 10 & 16)
  flop_ss_gate     u_gate (.clk(clk), .d(d), .s(s), .q(q_gate));
  flop_ss_dataflow u_df   (.clk(clk), .d(d), .s(s), .q(q_df));
  flop_ss_behav    u_bh   (.clk(clk), .d(d), .s(s), .q(q_bh));

  // 20 ns clock generator (50 MHz)
  initial begin
    clk = 1'b0;
    forever #10 clk = ~clk;
  end

  // Waveform dump for EPWave / GTKWave
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
  end

  // Stimulus process: inputs change on the falling edge (Slide 10 & 17)
  initial begin
    mismatches = 0;
    s = 1'b0;
    d = 1'b0;

    // Time 0 ns: falling edge -> s=0, d=0
    #20; // 20 ns: falling edge -> s=0, d=1
    s = 1'b0; d = 1'b1;

    #20; // 40 ns: falling edge -> s=0, d=0
    s = 1'b0; d = 1'b0;

    #20; // 60 ns: falling edge -> s=1, d=0 (synchronous set asserted)
    s = 1'b1; d = 1'b0;

    #20; // 80 ns: falling edge -> s=0, d=0
    s = 1'b0; d = 1'b0;

    #20; // 100 ns: falling edge -> s=0, d=1
    s = 1'b0; d = 1'b1;

    #20; // 120 ns: falling edge -> s=1, d=0 (synchronous set asserted)
    s = 1'b1; d = 1'b0;

    #20; // 140 ns: falling edge -> s=0, d=0
    s = 1'b0; d = 1'b0;

    #30; // Wait past the last check at 158 ns
    $display("# RESULT: %0d mismatches -> %s", mismatches, (mismatches == 0) ? "PASS" : "FAIL");
    $finish;
  end

  // Checker process: 8 ns after each rising edge (Slide 10 & 17)
  initial begin
    $display("#   time | inputs  | gate / dataflow / behavioral | check");
    
    // First rising edge at 10 ns -> check at 18 ns
    #18;
    check_step();

    // Subsequent checks every 20 ns (38, 58, 78, 98, 118, 138, 158 ns)
    repeat (7) begin
      #20;
      check_step();
    end
  end

  task check_step;
    reg ok;
    begin
      ok = (q_gate === q_bh) && (q_df === q_bh);
      if (!ok) mismatches = mismatches + 1;
      $display("# %4dns | s=%b d=%b | q_gate=%b q_df=%b q_bh=%b |       %s",
               $time, s, d, q_gate, q_df, q_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

endmodule
