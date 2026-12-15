`include "uvm_macros.svh"
import uvm_pkg::*;
import alu_pkg::*;
import alu_ext_pkg::*;

module tb_top;
  logic clk = 0;
  always #5 clk = ~clk;

  alu_if vif(clk);

  alu dut (
    .clk      (clk),
    .rst_n    (vif.rst_n),
    .a        (vif.a),
    .b        (vif.b),
    .op       (vif.op),
    .valid_in (vif.valid_in),
    .result   (vif.result),
    .valid_out(vif.valid_out)
  );

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db#(virtual alu_if)::set(null, "uvm_test_top.env.agt.*", "vif", vif);
    uvm_config_db#(virtual alu_if)::set(null, "uvm_test_top.env.agt_passive.*", "vif", vif);
    run_test();
  end
endmodule
