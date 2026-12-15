interface alu_if (input logic clk);
  logic       rst_n;
  logic [7:0] a, b;
  logic [1:0] op;
  logic       valid_in;
  logic [8:0] result;
  logic       valid_out;

  clocking drv_cb @(posedge clk);
    default input #1 output #1;
    output a, b, op, valid_in;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1;
    input a, b, op, valid_in, result, valid_out;
  endclocking

`ifdef ENABLE_SVA
  // Lab Extension L3: Lecture 10B SVA protocol assertions
  property p_valid_out_1cyc;
    @(posedge clk) disable iff (!rst_n)
      valid_in |=> valid_out;
  endproperty
  a_valid_out_1cyc: assert property (p_valid_out_1cyc)
    else $error("SVA FAIL [a_valid_out_1cyc] @ %0t: valid_out not asserted 1 cycle after valid_in", $time);

  property p_valid_out_only_after_in;
    @(posedge clk) disable iff (!rst_n)
      !valid_in |=> !valid_out;
  endproperty
  a_valid_out_only_after_in: assert property (p_valid_out_only_after_in)
    else $error("SVA FAIL [a_valid_out_only_after_in] @ %0t: spurious valid_out without prior valid_in", $time);

  property p_result_no_x;
    @(posedge clk) disable iff (!rst_n)
      valid_out |-> !$isunknown(result);
  endproperty
  a_result_no_x: assert property (p_result_no_x)
    else $error("SVA FAIL [a_result_no_x] @ %0t: result contains X/Z when valid_out=1", $time);

  c_valid_pulse: cover property (@(posedge clk) disable iff (!rst_n) valid_in ##1 valid_out);
`endif
endinterface
