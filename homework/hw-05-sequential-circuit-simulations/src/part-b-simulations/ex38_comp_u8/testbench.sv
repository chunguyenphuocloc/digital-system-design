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
  wire cmp_gate, cmp_df, cmp_bh;
  integer errors, k, seed;

  comp_u8_gate     u_gate (.a(a), .b(b), .cmp(cmp_gate));
  comp_u8_dataflow u_df   (.a(a), .b(b), .cmp(cmp_df));
  comp_u8_behav    u_bh   (.a(a), .b(b), .cmp(cmp_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((cmp_gate !== cmp_df) || (cmp_df !== cmp_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%b df=%b bh=%b", tag, $time, cmp_gate, cmp_df, cmp_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | a=%h b=%h | cmp_gate=%b cmp_df=%b cmp_bh=%b | %s",
                 $time, a, b, cmp_gate, cmp_df, cmp_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 38 | 8-bit unsigned comparator (a >= b)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs    | gate / dataflow / behavioral | check");

    a = 8'h80; b = 8'h7F; #10; check("GT");
    a = 8'h55; b = 8'h55; #10; check("EQ");
    a = 8'h12; b = 8'h90; #10; check("LT");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {a, b} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 38: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 38: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
