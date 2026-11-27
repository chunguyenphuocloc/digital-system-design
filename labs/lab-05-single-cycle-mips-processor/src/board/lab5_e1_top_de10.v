`timescale 1ns/1ps
// ============================================================================
//  lab5_e1_top_de10: Experiment 1 - Building Blocks & 32-bit ALU Vector Test
//  on Terasic DE10-Standard (Cyclone V SoC 5CSXFC6D6F31C6)
//  - SW[3:0] : Selects 1 of 16 test vectors from alu.tv (0..F)
//  - SW[8]   : 0 = show result[15:0] on HEX3..HEX0; 1 = show result[31:16]
//  - HEX5    : Vector index SW[3:0] (0..F)
//  - HEX4    : ALUControl[2:0] (0:AND, 1:OR, 2:ADD, 6:SUB, 7:SLT)
//  - HEX3..0 : ALU 32-bit result slice
//  - LEDR[0] : PASS flag (1 when ALU result & zero match expected vector)
//  - LEDR[1] : ALU zero flag
//  - LEDR[9:7]: ALUControl[2:0]
// ============================================================================
module lab5_e1_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg [2:0]  alucontrol;
  reg [31:0] a, b, exp_result;
  reg        exp_zero;

  always @(*) begin
    case (SW[3:0])
      4'h0: begin alucontrol=3'd2; a=32'h00000000; b=32'h00000000; exp_result=32'h00000000; exp_zero=1'b1; end
      4'h1: begin alucontrol=3'd2; a=32'h00000005; b=32'h00000007; exp_result=32'h0000000C; exp_zero=1'b0; end
      4'h2: begin alucontrol=3'd2; a=32'hFFFFFFFF; b=32'h00000001; exp_result=32'h00000000; exp_zero=1'b1; end
      4'h3: begin alucontrol=3'd2; a=32'h7FFFFFFF; b=32'h00000001; exp_result=32'h80000000; exp_zero=1'b0; end
      4'h4: begin alucontrol=3'd6; a=32'h0000000C; b=32'h00000005; exp_result=32'h00000007; exp_zero=1'b0; end
      4'h5: begin alucontrol=3'd6; a=32'h00000005; b=32'h00000005; exp_result=32'h00000000; exp_zero=1'b1; end
      4'h6: begin alucontrol=3'd6; a=32'h00000005; b=32'h0000000C; exp_result=32'hFFFFFFF9; exp_zero=1'b0; end
      4'h7: begin alucontrol=3'd0; a=32'hF0F0F0F0; b=32'h0F0F0F0F; exp_result=32'h00000000; exp_zero=1'b1; end
      4'h8: begin alucontrol=3'd0; a=32'hFF00FF00; b=32'h0F0F0F0F; exp_result=32'h0F000F00; exp_zero=1'b0; end
      4'h9: begin alucontrol=3'd1; a=32'hF0F0F0F0; b=32'h0F0F0F0F; exp_result=32'hFFFFFFFF; exp_zero=1'b0; end
      4'hA: begin alucontrol=3'd1; a=32'h00000000; b=32'h00000000; exp_result=32'h00000000; exp_zero=1'b1; end
      4'hB: begin alucontrol=3'd7; a=32'h00000003; b=32'h00000005; exp_result=32'h00000001; exp_zero=1'b0; end
      4'hC: begin alucontrol=3'd7; a=32'h00000005; b=32'h00000003; exp_result=32'h00000000; exp_zero=1'b1; end
      4'hD: begin alucontrol=3'd7; a=32'hFFFFFFFB; b=32'h00000003; exp_result=32'h00000001; exp_zero=1'b0; end
      4'hE: begin alucontrol=3'd7; a=32'h80000000; b=32'h00000001; exp_result=32'h00000001; exp_zero=1'b0; end
      4'hF: begin alucontrol=3'd7; a=32'h7FFFFFFF; b=32'hFFFFFFFF; exp_result=32'h00000000; exp_zero=1'b1; end
    endcase
  end

  wire [31:0] result;
  wire        zero;
  alu dut (.a(a), .b(b), .alucontrol(alucontrol), .result(result), .zero(zero));

  wire pass = (result == exp_result) && (zero == exp_zero);
  wire [15:0] show = SW[8] ? result[31:16] : result[15:0];

  assign LEDR = {alucontrol, 5'b0, zero, pass};

  hex7seg h5 (.hex(SW[3:0]),             .seg(HEX5));
  hex7seg h4 (.hex({1'b0, alucontrol}),  .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]),         .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),          .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),           .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),           .seg(HEX0));
endmodule
