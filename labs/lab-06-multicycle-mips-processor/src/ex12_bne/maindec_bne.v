// maindec_bne: Lab Exercise 12 - Multicycle MIPS Moore FSM extended with BNE (state S12)
//   Student: Chu Nguyen Phuoc Loc
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, bne, iord, memtoreg, regdst,
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  parameter FETCH   = 4'd0;
  parameter DECODE  = 4'd1;
  parameter MEMADR  = 4'd2;
  parameter MEMRD   = 4'd3;
  parameter MEMWB   = 4'd4;
  parameter MEMWR   = 4'd5;
  parameter RTYPEEX = 4'd6;
  parameter RTYPEWB = 4'd7;
  parameter BEQEX   = 4'd8;
  parameter ADDIEX  = 4'd9;
  parameter ADDIWB  = 4'd10;
  parameter JEX     = 4'd11;
  parameter BNEEX   = 4'd12;   // NEW: S12 BNE Execute (if A != B: PC <- ALUOut)

  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, BNE = 6'b000101, ADDI = 6'b001000, J = 6'b000010;

  reg [3:0]  nextstate;
  reg [15:0] controls;

  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;

  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 BNE:     nextstate = BNEEX;     // NEW transition S1 -> S12
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 default: nextstate = 4'bx;
               endcase
      MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;
      MEMRD:   nextstate = MEMWB;
      MEMWB:   nextstate = FETCH;
      MEMWR:   nextstate = FETCH;
      RTYPEEX: nextstate = RTYPEWB;
      RTYPEWB: nextstate = FETCH;
      BEQEX:   nextstate = FETCH;
      ADDIEX:  nextstate = ADDIWB;
      ADDIWB:  nextstate = FETCH;
      JEX:     nextstate = FETCH;
      BNEEX:   nextstate = FETCH;                // NEW transition S12 -> S0
      default: nextstate = 4'bx;
    endcase

  // 16-bit control word: {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, bne, iord, memtoreg, regdst, alusrcb, pcsrc, aluop}
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, bne, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (state)                 // pmirabnimr  bb pp aa
      FETCH:   controls = 16'b1010000000_01_00_00;
      DECODE:  controls = 16'b0000000000_11_00_00;
      MEMADR:  controls = 16'b0000100000_10_00_00;
      MEMRD:   controls = 16'b0000000100_00_00_00;
      MEMWB:   controls = 16'b0001000010_00_00_00;
      MEMWR:   controls = 16'b0100000100_00_00_00;
      RTYPEEX: controls = 16'b0000100000_00_00_10;
      RTYPEWB: controls = 16'b0001000001_00_00_00;
      BEQEX:   controls = 16'b0000110000_00_01_01;
      ADDIEX:  controls = 16'b0000100000_10_00_00;
      ADDIWB:  controls = 16'b0001000000_00_00_00;
      JEX:     controls = 16'b1000000000_00_10_00;
      BNEEX:   controls = 16'b0000101000_00_01_01; // ALUSrcA=1, bne=1, PCSrc=01(ALUOut), ALUOp=01(sub)
      default: controls = 16'bx;
    endcase
endmodule
