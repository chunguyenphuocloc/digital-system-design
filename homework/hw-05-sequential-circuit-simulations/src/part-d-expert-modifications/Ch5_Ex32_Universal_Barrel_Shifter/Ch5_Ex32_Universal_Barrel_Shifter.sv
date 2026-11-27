`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 5 (Ex. 32): 8-bit Universal Barrel Shifter (SLL, SRL, SRA, ROL by 0..7)
module universal_shifter8 (input [7:0] di, input [2:0] sel, input [1:0] mode, output reg [7:0] so);
  wire signed [7:0] di_s = di;
  wire [15:0] dbl = {di, di} << sel;
  always @(*) begin
    case (mode)
      2'b00:   so = di << sel;        // Logical left
      2'b01:   so = di >> sel;        // Logical right
      2'b10:   so = di_s >>> sel;     // Arithmetic right
      default: so = dbl[15:8];        // Rotate left
    endcase
  end
endmodule

module tb;
  reg [7:0] di; reg [2:0] sel; reg [1:0] mode; wire [7:0] so; integer errors = 0;
  universal_shifter8 dut (.di(di), .sel(sel), .mode(mode), .so(so));
  initial begin
    $display("=== Part D Ch5 Ex32: Universal 8-bit Barrel Shifter (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    di = 8'b1010_0101; sel = 3'd3;
    mode = 2'b00; #5; $display("SLL by 3: di=%b -> so=%b (0x%02h)", di, so, so);
    if (so !== 8'b0010_1000) errors = errors + 1;
    mode = 2'b01; #5; $display("SRL by 3: di=%b -> so=%b (0x%02h)", di, so, so);
    if (so !== 8'b0001_0100) errors = errors + 1;
    mode = 2'b10; #5; $display("SRA by 3: di=%b -> so=%b (0x%02h)", di, so, so);
    if (so !== 8'b1111_0100) errors = errors + 1;
    mode = 2'b11; #5; $display("ROL by 3: di=%b -> so=%b (0x%02h)", di, so, so);
    if (so !== 8'b0010_1101) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch5_Ex32: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
