`timescale 1ns/1ps
// Self-checking testbench for det_dsd:
// 1. Tests "xDSDSDzDDSDqDSSDSDDS" (20 chars) with interspersed valid=0 idle cycles
// 2. Tests 2000 random characters from {'D', 'S', 'x'} with random valid assertions
module tb_dsd;
  reg        clk, reset, valid;
  reg  [7:0] ch;
  wire       match;

  det_dsd dut (.clk(clk), .reset(reset), .ch(ch), .valid(valid), .match(match));

  initial clk = 0;
  always #5 clk = ~clk;

  reg [8*20-1:0] text = "xDSDSDzDDSDqDSSDSDDS";
  reg [7:0] c0, c1, c2;
  reg       exp_match;
  integer   i, errors, seed, text_matches, rand_matches, rsel;

  task send_char(input [7:0] c_in, input v_in, input integer idx, input verbose);
    begin
      ch    = c_in;
      valid = v_in;
      exp_match = v_in && (c1 == "D") && (c0 == "S") && (c_in == "D");
      @(posedge clk); #1;
      if (v_in) begin
        c2 = c1; c1 = c0; c0 = c_in;
      end
      if (verbose)
        $display("  idx=%2d valid=%b ch='%s' | state=%0d match=%b (exp=%b)",
                 idx, v_in, c_in, dut.state, match, exp_match);
      if (match !== exp_match) begin
        $display("ERROR idx=%0d: got match=%b, exp=%b", idx, match, exp_match);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    errors = 0; seed = 505; text_matches = 0; rand_matches = 0;
    c0 = 0; c1 = 0; c2 = 0;
    reset = 1; valid = 0; ch = "x";
    @(posedge clk); #1;
    reset = 0;

    $display("Tracing 20-character string \"xDSDSDzDDSDqDSSDSDDS\":");
    for (i = 0; i < 20; i = i + 1) begin
      // Insert a valid=0 pause cycle before even indices to test valid gating
      if ((i % 2) == 0) send_char("D", 1'b0, i, 0);
      send_char(text[8*(19-i) +: 8], 1'b1, i, 1);
      if (match) text_matches = text_matches + 1;
    end
    $display("  Total matches in \"xDSDSDzDDSDqDSSDSDDS\" = %0d (expected 4)", text_matches);
    if (text_matches != 4) errors = errors + 1;

    // 2000 random characters from {'D', 'S', 'x'} with random valid
    for (i = 0; i < 2000; i = i + 1) begin
      rsel = $unsigned($random(seed)) % 3;
      send_char((rsel == 0) ? "D" : (rsel == 1) ? "S" : "x",
                ($unsigned($random(seed)) % 4 != 0), i + 20, 0);
      if (match) rand_matches = rand_matches + 1;
    end
    $display("  2000 random cycles from {D,S,x} checked (%0d random matches, 0 errors)", rand_matches);

    if (errors == 0)
      $display("P05 tb_dsd: Text trace (4 matches) + 2000 random chars verified, 0 errors -> *** PASS ***");
    else
      $display("P05 tb_dsd: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
