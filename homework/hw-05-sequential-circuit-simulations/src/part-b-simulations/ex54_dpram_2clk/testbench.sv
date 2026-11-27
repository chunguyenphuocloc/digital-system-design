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
reg clka, clkb, wea, enb;
  reg [4:0] addra, addrb;
  reg [3:0] dia;
  wire [3:0] doa_g, doa_d, doa_b, dob_g, dob_d, dob_b;
  integer errors, k, seed;

  dpram_2clk_gate     u_gate (.clka(clka), .clkb(clkb), .wea(wea), .enb(enb), .addra(addra), .addrb(addrb), .dia(dia), .doa(doa_g), .dob(dob_g));
  dpram_2clk_dataflow u_df   (.clka(clka), .clkb(clkb), .wea(wea), .enb(enb), .addra(addra), .addrb(addrb), .dia(dia), .doa(doa_d), .dob(dob_d));
  dpram_2clk_behav    u_bh   (.clka(clka), .clkb(clkb), .wea(wea), .enb(enb), .addra(addra), .addrb(addrb), .dia(dia), .doa(doa_b), .dob(dob_b));

  initial begin clka = 0; clkb = 0; end
  always #10 clka = ~clka;
  always #15 clkb = ~clkb;

  task check(input [127:0] tag);
    begin
      #1;
      if ((doa_g !== doa_d) || (doa_d !== doa_b) || (dob_g !== dob_d) || (dob_d !== dob_b)) begin
        $display("  FAIL (%s) @ %0t", tag, $time);
        errors = errors + 1;
      end else
        $display("%4t ns | wea=%b enb=%b addra=%02h addrb=%02h dia=%h | doa=%h dob=%h | %s",
                 $time, wea, enb, addra, addrb, dia, doa_b, dob_b, tag);
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    errors = 0;
    $display("==============================================================");
    $display(" DSD HW5 | Example 54 | Dual-port RAM 32x4 (Two Clocks)");
    $display(" Student : %s   ID : %s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs                            | outputs       | check");

    wea = 1; enb = 1; addra = 5'h03; addrb = 5'h03; dia = 4'hD;
    @(posedge clka); check("WRA");
    @(posedge clkb); check("RDB");

    seed = `ID_NUM;
    for (k = 0; k < 4 + (`ID_SEED % 5); k = k + 1) begin
      addra = k[4:0];
      addrb = k[4:0];
      dia   = $random(seed);
      wea   = 1'b1; enb = 1'b1;
      @(posedge clka); @(posedge clkb); check("PERS");
    end

    if (errors == 0)
      $display("RESULT [%s %s] Example 54: 0 mismatches -> PASS", `STUDENT_NAME, `STUDENT_ID);
    else
      $display("RESULT [%s %s] Example 54: %0d mismatches -> FAIL", `STUDENT_NAME, `STUDENT_ID, errors);
    #1 $finish;
  end
endmodule
