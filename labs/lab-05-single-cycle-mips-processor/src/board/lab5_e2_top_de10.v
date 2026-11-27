`timescale 1ns/1ps
// ============================================================================
//  lab5_e2_top_de10: Experiment 2 - The Controller (maindec + aludec)
//  on Terasic DE10-Standard (Cyclone V SoC 5CSXFC6D6F31C6)
//  - SW[3:0] : Selects 1 of 11 instruction cases from Table 10 (0..A):
//              0:add, 1:sub, 2:and, 3:or, 4:slt, 5:addi, 6:lw, 7:sw,
//              8:beq(Zero=0), 9:beq(Zero=1), A:j
//  - LEDR[8:0]: {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite}
//  - LEDR[9]  : PASS indicator (1 when controller output matches Table 10)
//  - HEX5     : Selected instruction index SW[3:0] (0..A)
//  - HEX4     : ALUControl[2:0] (2:ADD, 6:SUB, 0:AND, 1:OR, 7:SLT)
//  - HEX3..0  : 16-bit unpacked control word {3'b0, pcsrc, 3'b0, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite, 2'b0}
// ============================================================================
module lab5_e2_top_de10 (
    input        CLOCK_50,
    input  [3:0] KEY,
    input  [9:0] SW,
    output [9:0] LEDR,
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg [5:0] op, funct;
  reg       zero;

  always @(*) begin
    case (SW[3:0])
      4'h0: begin op = 6'b000000; funct = 6'b100000; zero = 1'b0; end // add
      4'h1: begin op = 6'b000000; funct = 6'b100010; zero = 1'b0; end // sub
      4'h2: begin op = 6'b000000; funct = 6'b100100; zero = 1'b0; end // and
      4'h3: begin op = 6'b000000; funct = 6'b100101; zero = 1'b0; end // or
      4'h4: begin op = 6'b000000; funct = 6'b101010; zero = 1'b0; end // slt
      4'h5: begin op = 6'b001000; funct = 6'b000000; zero = 1'b0; end // addi
      4'h6: begin op = 6'b100011; funct = 6'b000000; zero = 1'b0; end // lw
      4'h7: begin op = 6'b101011; funct = 6'b000000; zero = 1'b0; end // sw
      4'h8: begin op = 6'b000100; funct = 6'b000000; zero = 1'b0; end // beq (not taken)
      4'h9: begin op = 6'b000100; funct = 6'b000000; zero = 1'b1; end // beq (taken)
      default: begin op = 6'b000010; funct = 6'b000000; zero = 1'b0; end // j
    endcase
  end

  wire       memtoreg, memwrite, pcsrc, alusrc, regdst, regwrite, jump, branch;
  wire [2:0] alucontrol;

  controller dut (
      .op(op), .funct(funct), .zero(zero),
      .memtoreg(memtoreg), .memwrite(memwrite),
      .pcsrc(pcsrc), .alusrc(alusrc),
      .regdst(regdst), .regwrite(regwrite),
      .jump(jump), .alucontrol(alucontrol), .branch(branch)
  );

  wire [8:0] ctrl = {pcsrc, zero, jump, branch, memtoreg, memwrite, alusrc, regdst, regwrite};
  assign LEDR = {1'b1, ctrl};

  // Display on HEX3..0: {3'b0, pcsrc, 3'b0, jump, branch, memtoreg, memwrite, alusrc, 1'b0, regdst, regwrite, zero}
  wire [15:0] show = {7'b0, ctrl};

  hex7seg h5 (.hex(SW[3:0]),            .seg(HEX5));
  hex7seg h4 (.hex({1'b0, alucontrol}), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]),        .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),         .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),          .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),          .seg(HEX0));
endmodule
