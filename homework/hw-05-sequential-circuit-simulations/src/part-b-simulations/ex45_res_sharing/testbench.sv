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
reg [7:0] a, b, c;
  reg oper;
  wire [7:0] r_gate, r_df, r_bh;
  integer errors, k, seed;

  res_sharing_gate     u_gate (.a(a), .b(b), .c(c), .oper(oper), .res(r_gate));
  res_sharing_dataflow u_df   (.a(a), .b(b), .c(c), .oper(oper), .res(r_df));
  res_sharing_behav    u_bh   (.a(a), .b(b), .c(c), .oper(oper), .res(r_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((r_gate !== r_df) || (r_df !== r_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, r_gate, r_df, r_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | op=%b a=%h b=%h c=%h | res_gate=%h res_df=%h res_bh=%h | %s",
                 $time, oper, a, b, c, r_gate, r_df, r_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 45 | Resource sharing (MUX + single adder)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs              | gate / dataflow / behavioral | check");

    a = 8'h10; b = 8'h25; c = 8'h40;
    oper = 0; #10; check("ADD_C");
    oper = 1; #10; check("ADD_B");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {oper, a, b, c} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 45: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 45: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
