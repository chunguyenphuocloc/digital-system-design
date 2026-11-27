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
reg clk;
  reg [7:0] a;
  reg [3:0] b;
  wire [11:0] r_gate, r_df, r_bh;
  integer errors, k, seed;

  mult_pipe_u8x4_gate     u_gate (.clk(clk), .a(a), .b(b), .res(r_gate));
  mult_pipe_u8x4_dataflow u_df   (.clk(clk), .a(a), .b(b), .res(r_df));
  mult_pipe_u8x4_behav    u_bh   (.clk(clk), .a(a), .b(b), .res(r_bh));

  initial clk = 0;
  always #10 clk = ~clk;

  task check(input [127:0] tag);
    begin
      #1;
      if ((r_gate !== r_df) || (r_df !== r_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, r_gate, r_df, r_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | a=%h b=%h | res_gate=%h res_df=%h res_bh=%h | %s",
                 $time, a, b, r_gate, r_df, r_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 43 | 3-stage pipelined 8x4 multiplier");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs   | gate / dataflow / behavioral   | check");

    a = 8'h12; b = 4'h3; @(posedge clk); check("REG1");
    a = 8'hFF; b = 4'hF; @(posedge clk); check("REG2");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {b, a} = $random(seed);
      @(posedge clk); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 43: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 43: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
