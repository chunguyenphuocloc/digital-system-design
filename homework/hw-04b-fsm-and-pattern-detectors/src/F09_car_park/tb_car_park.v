`timescale 1ns/1ps
// Self-checking testbench for car_park: tests multi-clock beam holds,
// complete entries, complete exits, and turn-backs at every depth.
module tb_car_park;
  reg        clk, reset, a, b;
  wire       enter, leave, full;
  wire [3:0] count;

  car_park #(.CAP(5)) dut (
      .clk(clk), .reset(reset), .a(a), .b(b),
      .enter(enter), .leave(leave), .count(count), .full(full)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  integer ref_count, errors, i, action;

  task drive_ab(input [1:0] val, input integer n_clks);
    integer k;
    begin
      {a, b} = val;
      for (k = 0; k < n_clks; k = k + 1) begin
        @(posedge clk); #1;
      end
    end
  endtask

  task do_enter(input integer hold_clks);
    begin
      drive_ab(2'b10, hold_clks);
      drive_ab(2'b11, hold_clks);
      drive_ab(2'b01, hold_clks);
      drive_ab(2'b00, 1);
      if (ref_count < 5) ref_count = ref_count + 1;
      if (count !== ref_count[3:0] || full !== (ref_count == 5)) begin
        $display("ERROR after enter: count=%0d (exp %0d) full=%b", count, ref_count, full);
        errors = errors + 1;
      end
    end
  endtask

  task do_exit(input integer hold_clks);
    begin
      drive_ab(2'b01, hold_clks);
      drive_ab(2'b11, hold_clks);
      drive_ab(2'b10, hold_clks);
      drive_ab(2'b00, 1);
      if (ref_count > 0) ref_count = ref_count - 1;
      if (count !== ref_count[3:0] || full !== (ref_count == 5)) begin
        $display("ERROR after exit: count=%0d (exp %0d) full=%b", count, ref_count, full);
        errors = errors + 1;
      end
    end
  endtask

  task do_turnback_in;
    begin
      drive_ab(2'b10, 2);
      drive_ab(2'b11, 2);
      drive_ab(2'b01, 2);
      drive_ab(2'b11, 2); // hesitation even after reaching 01!
      drive_ab(2'b10, 2);
      drive_ab(2'b00, 1);
      if (count !== ref_count[3:0]) begin
        $display("ERROR turnback_in changed count to %0d (exp %0d)", count, ref_count);
        errors = errors + 1;
      end
    end
  endtask

  task do_turnback_out;
    begin
      drive_ab(2'b01, 2);
      drive_ab(2'b11, 2);
      drive_ab(2'b01, 2);
      drive_ab(2'b00, 1);
      if (count !== ref_count[3:0]) begin
        $display("ERROR turnback_out changed count to %0d (exp %0d)", count, ref_count);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    errors = 0; ref_count = 0;
    reset = 1; a = 0; b = 0;
    @(posedge clk); #1;
    reset = 0;

    // 1. 3 cars enter, 1 turns back from inside, 2 more enter -> full (count = 5)
    do_enter(2);
    do_enter(1);
    do_turnback_in();
    do_enter(3);
    do_turnback_out();
    do_enter(1);
    do_enter(2);
    $display("  After 5 entries + 2 turn-backs: count=%0d, full=%b (exp count=5, full=1)", count, full);

    // 2. 2 cars exit -> count = 3
    do_exit(2);
    do_exit(1);
    $display("  After 2 exits: count=%0d, full=%b (exp count=3, full=0)", count, full);

    // 3. 30 random operations (enter, exit, turnback_in, turnback_out)
    for (i = 0; i < 30; i = i + 1) begin
      action = $unsigned($random) % 4;
      case (action)
        0: do_enter(($unsigned($random) % 3) + 1);
        1: do_exit(($unsigned($random) % 3) + 1);
        2: do_turnback_in();
        3: do_turnback_out();
      endcase
    end
    $display("  After 30 random events: count=%0d (ref=%0d), full=%b", count, ref_count, full);

    if (errors == 0)
      $display("F09 tb_car_park: All entries, exits, and turn-backs verified, 0 errors -> *** PASS ***");
    else
      $display("F09 tb_car_park: %0d errors -> *** FAIL ***", errors);
    $finish;
  end
endmodule
