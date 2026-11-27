`timescale 1ns/1ps
// Self-checking testbench running washer_bin and washer_onehot side by side
module tb_washer;
  reg  clk, reset, start, full, tdone, empty;
  wire vin_b, mot_b, vout_b, sp_b, ts_b;
  wire vin_o, mot_o, vout_o, sp_o, ts_o;

  washer_bin u_bin (
      .clk(clk), .reset(reset), .start(start), .full(full), .tdone(tdone), .empty(empty),
      .valve_in(vin_b), .motor(mot_b), .valve_out(vout_b), .spin(sp_b), .tstart(ts_b)
  );
  washer_onehot u_oh (
      .clk(clk), .reset(reset), .start(start), .full(full), .tdone(tdone), .empty(empty),
      .valve_in(vin_o), .motor(mot_o), .valve_out(vout_o), .spin(sp_o), .tstart(ts_o)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer i, errors, seed;

  task check_cycle(input s_i, input f_i, input td_i, input e_i, input verbose);
    begin
      start = s_i; full = f_i; tdone = td_i; empty = e_i;
      #1;
      if ({vin_b, mot_b, vout_b, sp_b, ts_b} !== {vin_o, mot_o, vout_o, sp_o, ts_o}) begin
        $display("ERROR mismatch: bin=%b%b%b%b%b oh=%b%b%b%b%b",
                 vin_b, mot_b, vout_b, sp_b, ts_b, vin_o, mot_o, vout_o, sp_o, ts_o);
        errors = errors + 1;
      end
      if (verbose)
        $display("  bin_st=%0d oh_st=%b | in(s=%b f=%b t=%b e=%b) | vin=%b mot=%b vout=%b spin=%b tstart=%b",
                 u_bin.state, u_oh.state, start, full, tdone, empty,
                 vin_b, mot_b, vout_b, sp_b, ts_b);
      @(posedge clk); #1;
    end
  endtask

  initial begin
    errors = 0; seed = 123;
    reset = 1; start = 0; full = 0; tdone = 0; empty = 0;
    @(posedge clk); #1;
    reset = 0;

    $display("Directed full washing cycle:");
    check_cycle(0, 0, 0, 0, 1); // IDLE hold
    check_cycle(1, 0, 0, 0, 1); // IDLE -> FILL
    check_cycle(0, 0, 0, 0, 1); // FILL hold
    check_cycle(0, 1, 0, 0, 1); // FILL -> WASH (tstart=1)
    check_cycle(0, 0, 0, 0, 1); // WASH hold
    check_cycle(0, 0, 1, 0, 1); // WASH -> DRAIN
    check_cycle(0, 0, 0, 0, 1); // DRAIN hold
    check_cycle(0, 0, 0, 1, 1); // DRAIN -> SPIN (tstart=1)
    check_cycle(0, 0, 0, 0, 1); // SPIN hold
    check_cycle(0, 0, 1, 0, 1); // SPIN -> IDLE
    check_cycle(0, 0, 0, 0, 1); // Back in IDLE

    // 1000 random cycles
    for (i = 0; i < 1000; i = i + 1) begin
      check_cycle($random(seed)&1, $random(seed)&1, $random(seed)&1, $random(seed)&1, 0);
    end

    if (errors == 0)
      $display("F05 tb_washer: 1011 cycles checked (Binary == One-Hot in every clock), 0 errors -> *** PASS ***");
    else
      $display("F05 tb_washer: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
