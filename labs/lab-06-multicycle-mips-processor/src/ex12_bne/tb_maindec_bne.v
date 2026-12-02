// tb_maindec_bne: Lab Exercise 12 automatic testbench for 13-state maindec (with bne)
module tb_maindec_bne;
  reg        clk = 0, reset = 1;
  reg  [5:0] op = 0;
  wire       pcw, memw, irw, regw, srca, br, bne, iord, m2r, rdst;
  wire [1:0] srcb, pcsrc, aluop;
  wire [3:0] state;
  integer    errors = 0;
  maindec dut (clk, reset, op, pcw, memw, irw, regw, srca, br, bne, iord, m2r, rdst,
               srcb, pcsrc, aluop, state);
  always #5 clk = ~clk;
  task check_state(input [3:0] exp_s, input [15:0] exp_c, input [8*5-1:0] tag);
    reg [15:0] got;
    begin
      #1; got = {pcw, memw, irw, regw, srca, br, bne, iord, m2r, rdst, srcb, pcsrc, aluop};
      if (state !== exp_s || got !== exp_c) begin
        $display("ERROR %s: state=S%0d (exp S%0d) ctrl=%b (exp %b)", tag, state, exp_s, got, exp_c);
        errors = errors + 1;
      end
      @(posedge clk);
    end
  endtask
  localparam [15:0] C0=16'b1010000000_01_00_00, C1=16'b0000000000_11_00_00,
                    C2=16'b0000100000_10_00_00, C3=16'b0000000100_00_00_00,
                    C4=16'b0001000010_00_00_00, C5=16'b0100000100_00_00_00,
                    C6=16'b0000100000_00_00_10, C7=16'b0001000001_00_00_00,
                    C8=16'b0000110000_00_01_01, C9=16'b0000100000_10_00_00,
                    C10=16'b0001000000_00_00_00, C11=16'b1000000000_00_10_00,
                    C12=16'b0000101000_00_01_01;
  initial begin
    @(posedge clk); #1 reset = 0;
    op = 6'b100011; check_state(0,C0,"lw  "); check_state(1,C1,"lw  "); check_state(2,C2,"lw  "); check_state(3,C3,"lw  "); check_state(4,C4,"lw  "); $display("lw  : 5 cycles checked");
    op = 6'b101011; check_state(0,C0,"sw  "); check_state(1,C1,"sw  "); check_state(2,C2,"sw  "); check_state(5,C5,"sw  "); $display("sw  : 4 cycles checked");
    op = 6'b000000; check_state(0,C0,"R   "); check_state(1,C1,"R   "); check_state(6,C6,"R   "); check_state(7,C7,"R   "); $display("R   : 4 cycles checked");
    op = 6'b000100; check_state(0,C0,"beq "); check_state(1,C1,"beq "); check_state(8,C8,"beq "); $display("beq : 3 cycles checked");
    op = 6'b001000; check_state(0,C0,"addi"); check_state(1,C1,"addi"); check_state(9,C9,"addi"); check_state(10,C10,"addi"); $display("addi: 4 cycles checked");
    op = 6'b000010; check_state(0,C0,"j   "); check_state(1,C1,"j   "); check_state(11,C11,"j   "); $display("j   : 3 cycles checked");
    op = 6'b000101; check_state(0,C0,"bne "); check_state(1,C1,"bne "); check_state(12,C12,"bne "); check_state(0,C0,"bne "); $display("bne : 3 cycles checked (+ return to S0)");
    $display("maindec_bne FSM (13 states, 19 transitions): %0d errors -> %s", errors, errors ? "FAIL" : "PASS");
    $finish;
  end
endmodule
