`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 5 (Ex. 30): 8-to-3 Priority Encoder with Valid Output (valid = |sel)
module prio_enc_valid (input [7:0] sel, output reg [2:0] code, output valid);
  assign valid = |sel;
  always @(*) begin
    if      (sel[0]) code = 3'b000;
    else if (sel[1]) code = 3'b001;
    else if (sel[2]) code = 3'b010;
    else if (sel[3]) code = 3'b011;
    else if (sel[4]) code = 3'b100;
    else if (sel[5]) code = 3'b101;
    else if (sel[6]) code = 3'b110;
    else if (sel[7]) code = 3'b111;
    else             code = 3'b000;
  end
endmodule

module tb;
  reg [7:0] sel; wire [2:0] code; wire valid; integer errors = 0;
  prio_enc_valid dut (.sel(sel), .code(code), .valid(valid));
  initial begin
    $display("=== Part D Ch5 Ex30: Priority Encoder with Valid Flag (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    sel = 8'b0000_0000; #5;
    $display("sel=%b -> valid=%b code=%b (disambiguated zero input!)", sel, valid, code);
    if (valid !== 1'b0) errors = errors + 1;
    sel = 8'b1000_0000; #5;
    $display("sel=%b -> valid=%b code=%b (bit 7 active!)", sel, valid, code);
    if (valid !== 1'b1 || code !== 3'b111) errors = errors + 1;
    sel = 8'b1000_0001; #5;
    $display("sel=%b -> valid=%b code=%b (bit 0 highest priority!)", sel, valid, code);
    if (valid !== 1'b1 || code !== 3'b000) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch5_Ex30: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
