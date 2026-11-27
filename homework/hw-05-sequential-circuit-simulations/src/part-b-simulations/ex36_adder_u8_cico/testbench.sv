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
reg [7:0] a, b;
  reg ci;
  wire [7:0] s_gate, s_df, s_bh;
  wire co_gate, co_df, co_bh;
  integer errors, k, seed;

  adder_u8_cico_gate     u_gate (.a(a), .b(b), .ci(ci), .sum(s_gate), .co(co_gate));
  adder_u8_cico_dataflow u_df   (.a(a), .b(b), .ci(ci), .sum(s_df),   .co(co_df));
  adder_u8_cico_behav    u_bh   (.a(a), .b(b), .ci(ci), .sum(s_bh),   .co(co_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((s_gate !== s_df) || (s_df !== s_bh) || (co_gate !== co_df) || (co_df !== co_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b_%h df=%b_%h bh=%b_%h", tag, $time, co_gate, s_gate, co_df, s_df, co_bh, s_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | ci=%b a=%h b=%h | co=%b sum_gate=%h sum_df=%h sum_bh=%h | %s",
                 $time, ci, a, b, co_bh, s_gate, s_df, s_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 36 | 8-bit unsigned adder with ci + co");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs         | gate / dataflow / behavioral       | check");

    ci = 0; a = 8'hFF; b = 8'h00; #10; check("MAX0");
    ci = 1; a = 8'hFF; b = 8'h00; #10; check("MAX1");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {ci, a, b} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 36: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 36: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
