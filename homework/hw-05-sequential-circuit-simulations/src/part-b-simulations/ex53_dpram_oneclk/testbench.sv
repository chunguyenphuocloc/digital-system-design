`timescale 1ns/1ns
// =============================================================================
//  STUDENT IDENTIFICATION (mandatory — DSD Homework 5 Section 2.1)
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45
// =============================================================================

module tb;
reg clk, we;
  reg [4:0] a, dpra;
  reg [3:0] di;
  wire [3:0] spo_g, spo_d, spo_b, dpo_g, dpo_d, dpo_b;
  integer errors, k, seed;

  dpram_oneclk_gate     u_gate (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di), .spo(spo_g), .dpo(dpo_g));
  dpram_oneclk_dataflow u_df   (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di), .spo(spo_d), .dpo(dpo_d));
  dpram_oneclk_behav    u_bh   (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di), .spo(spo_b), .dpo(dpo_b));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((spo_g !== spo_d) || (spo_d !== spo_b) || (dpo_g !== dpo_d) || (dpo_d !== dpo_b)) begin
        $display("  FAIL (%s) @ %0t", tag, $time);
        errors = errors + 1;
      end else
        $display("%4t ns | we=%b a=%02h dpra=%02h di=%h | spo=%h dpo=%h | %s",
                 $time, we, a, dpra, di, spo_b, dpo_b, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 53 | Dual-port RAM 32x4 (One Clock)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs                  | outputs       | check");

    we = 1; a = 5'h01; dpra = 5'h00; di = 4'h7; @(posedge clk); check("WR1");
    we = 1; a = 5'h02; dpra = 5'h01; di = 4'hB; @(posedge clk); check("WR2_RD1");
    we = 0; a = 5'h02; dpra = 5'h01; di = 4'h0; @(posedge clk); check("RD2_RD1");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      a    = k[4:0];
      dpra = (k > 0) ? (k[4:0] - 5'd1) : 5'd0;
      di   = $random(seed);
      we   = 1'b1;
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 53: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 53: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
