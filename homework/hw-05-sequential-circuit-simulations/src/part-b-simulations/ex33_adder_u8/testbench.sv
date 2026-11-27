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
  wire [7:0] s_gate, s_df, s_bh;
  integer errors, k, seed;

  adder_u8_gate     u_gate (.a(a), .b(b), .sum(s_gate));
  adder_u8_dataflow u_df   (.a(a), .b(b), .sum(s_df));
  adder_u8_behav    u_bh   (.a(a), .b(b), .sum(s_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((s_gate !== s_df) || (s_df !== s_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, s_gate, s_df, s_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | a=%h b=%h | sum_gate=%h sum_df=%h sum_bh=%h | %s",
                 $time, a, b, s_gate, s_df, s_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 33 | 8-bit unsigned adder");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs    | gate / dataflow / behavioral | check");

    a = 8'h12; b = 8'h34; #10; check("ADD1");
    a = 8'hF0; b = 8'h20; #10; check("WRAP");
    a = 8'hFF; b = 8'h01; #10; check("ZERO");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {a, b} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 33: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 33: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
