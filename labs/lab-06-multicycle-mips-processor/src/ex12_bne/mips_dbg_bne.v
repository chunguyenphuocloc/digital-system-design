// mips_dbg_bne: Debug-enabled multicycle MIPS with BNE (state S12) for DE10-Standard
module mips_dbg (input         clk, reset,
                 output [31:0] adr, writedata,
                 output        memwrite,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,
                 output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd,
                 output [3:0]  dbg_state);
  wire       zero, pcen, pcwrite, branch, bne, irwrite, regwrite;
  wire       alusrca, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [2:0] alucontrol;
  wire [5:0] op, funct;
  maindec md (clk, reset, op, pcwrite, memwrite, irwrite, regwrite,
              alusrca, branch, bne, iord, memtoreg, regdst,
              alusrcb, pcsrc, aluop, dbg_state);
  aludec  ad (funct, aluop, alucontrol);
  assign pcen = pcwrite | (branch & zero) | (bne & ~zero);
  datapath_dbg dp (clk, reset, pcen, irwrite, regwrite,
                   alusrca, iord, memtoreg, regdst, alusrcb, pcsrc, alucontrol,
                   op, funct, zero, adr, writedata, readdata,
                   dbg_ra, dbg_pc, dbg_instr, dbg_aluout, dbg_rd);
endmodule
