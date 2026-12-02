// mips_monitor_bne: Lab Exercise 12 protocol monitor + 13-state FSM coverage
module mips_monitor (input        clk, reset,
                     input [3:0]  state,
                     input [31:0] pc, instr,
                     input        pcen, irwrite, regwrite, memwrite, bne);
  integer errors = 0, i, j;
  integer visits [0:15];
  integer trans  [0:15][0:15];
  reg [3:0]  prev_state;
  reg [31:0] prev_pc, prev_instr;
  reg        prev_pcen, prev_irwrite, started = 0;
  initial for (i = 0; i < 16; i = i + 1) begin
    visits[i] = 0; for (j = 0; j < 16; j = j + 1) trans[i][j] = 0;
  end
  task fail(input [8*44-1:0] msg);
    begin $display("ASSERTION FAILED at %0t: %0s (state S%0d)", $time, msg, state); errors = errors + 1; end
  endtask
  always @(negedge clk) if (!reset) begin
    if (^state === 1'bx)                                     fail("state is x");
    if (memwrite && state != 5)                              fail("MemWrite outside S5");
    if (regwrite && state != 4 && state != 7 && state != 10) fail("RegWrite outside S4/S7/S10");
    if (irwrite && state != 0)                               fail("IRWrite outside S0");
    if (bne && state != 12)                                  fail("BNE asserted outside S12");
    if (started && !prev_irwrite && instr !== prev_instr)    fail("IR changed without IRWrite");
    if (started && !prev_pcen && pc !== prev_pc)             fail("PC changed without PCEn");
    visits[state] = visits[state] + 1;
    if (started) trans[prev_state][state] = trans[prev_state][state] + 1;
    prev_state = state; prev_pc = pc; prev_instr = instr;
    prev_pcen = pcen; prev_irwrite = irwrite; started = 1;
  end
  task report;
    integer ns, nt;
    begin
      ns = 0; nt = 0;
      $display("FSM coverage: state visits S0..S12:");
      for (i = 0; i < 13; i = i + 1) begin
        $write(" S%0d:%0d", i, visits[i]); if (visits[i] > 0) ns = ns + 1;
      end
      $display("");
      for (i = 0; i < 13; i = i + 1) for (j = 0; j < 13; j = j + 1) if (trans[i][j] > 0) nt = nt + 1;
      $display("states covered %0d/13, transitions covered %0d/19", ns, nt);
    end
  endtask
endmodule
