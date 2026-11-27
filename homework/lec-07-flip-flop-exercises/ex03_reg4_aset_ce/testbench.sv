// ============================================================================
// Digital Signal Design - Lecture 7: Verilog Programming Tutorial
// Chapter 1: Flip-flops, registers and latches
// Example 3: Self-checking Testbench for Ex 3 (Slide 10 & 23)
// ============================================================================

`timescale 1ns/1ps

module tb;
  reg        clk;
  reg  [3:0] d;
  reg        ce;
  reg        pre;
  wire [3:0] q_gate;
  wire [3:0] q_df;
  wire [3:0] q_bh;

  integer mismatches;

  // Instantiate the 3 models (Slide 10 & 22)
  reg4_aset_ce_gate     u_gate (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_gate));
  reg4_aset_ce_dataflow u_df   (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_df));
  reg4_aset_ce_behav    u_bh   (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_bh));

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

  // Stimulus process (Slide 10 & 23)
  initial begin
    mismatches = 0;
    pre = 1'b0;
    ce  = 1'b1;
    d   = 4'h0;

    #20; pre = 1'b0; ce = 1'b1; d = 4'ha; // 20 ns
    #20; pre = 1'b0; ce = 1'b1; d = 4'h5; // 40 ns
    #20; pre = 1'b0; ce = 1'b0; d = 4'h3; // 60 ns: ce=0 disables loading

    #3;  pre = 1'b1;                      // 63 ns: async pre pulse in low phase!
    #5;  pre = 1'b0;                      // 68 ns: pre returns to 0

    #12; pre = 1'b0; ce = 1'b1; d = 4'hc; // 80 ns
    #20; pre = 1'b0; ce = 1'b1; d = 4'h9; // 100 ns

    #25; // 125 ns: end simulation
    $display("# RESULT: %0d mismatches -> %s", mismatches, (mismatches == 0) ? "PASS" : "FAIL");
    $finish;
  end

  // Checker process (Slide 23)
  initial begin
    #18; check_step("  clk"); // 18 ns
    #20; check_step("  clk"); // 38 ns
    #20; check_step("  clk"); // 58 ns
    #9;  check_step("async"); // 67 ns (async check)
    #11; check_step("  clk"); // 78 ns
    #20; check_step("  clk"); // 98 ns
    #20; check_step("  clk"); // 118 ns
  end

  task check_step(input [40:0] tag);
    reg ok;
    begin
      ok = (q_gate === q_bh) && (q_df === q_bh);
      if (!ok) mismatches = mismatches + 1;
      $display("# %3dns | %s pre=%b ce=%b d=%h | q_gate=%h q_df=%h q_bh=%h |       %s",
               $time, tag, pre, ce, d, q_gate, q_df, q_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

endmodule
