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
reg [7:0] di;
  reg [1:0] sel;
  wire [7:0] so_gate, so_df, so_bh;
  integer errors, k, seed;

  lshift_8bit_gate     u_gate (.di(di), .sel(sel), .so(so_gate));
  lshift_8bit_dataflow u_df   (.di(di), .sel(sel), .so(so_df));
  lshift_8bit_behav    u_bh   (.di(di), .sel(sel), .so(so_bh));

  task check(input [127:0] tag);
    begin
      #1;
      if ((so_gate !== so_df) || (so_df !== so_bh)) begin
        $display("  FAIL (%s) @ %0t: gate=%h df=%h bh=%h", tag, $time, so_gate, so_df, so_bh);
        errors = errors + 1;
      end else
        $display("%4t ns | sel=%b di=%h | so_gate=%h so_df=%h so_bh=%h | %s",
                 $time, sel, di, so_gate, so_df, so_bh, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 32 | 8-bit logical left barrel shifter");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs      | gate / dataflow / behavioral | check");

    di = 8'hA5;
    for (k = 0; k < 4; k = k + 1) begin sel = k[1:0]; #10; check("SHFT"); end

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      {sel, di} = $random(seed); #10; check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 32: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 32: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
