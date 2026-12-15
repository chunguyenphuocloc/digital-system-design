`include "uvm_macros.svh"
import uvm_pkg::*;

class hello_test extends uvm_test;
  `uvm_component_utils(hello_test)            // register with the factory

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    bit no_obj = $test$plusargs("NO_OBJECTION");
    if (!no_obj)
      phase.raise_objection(this);            // "I am busy, do not end the test"
    `uvm_info("HELLO", "Hello UVM world!", UVM_LOW)
    #10;
    `uvm_info("HELLO", $sformatf("time is now %0t", $time), UVM_MEDIUM)
    `uvm_info("HELLO", "this message needs +UVM_VERBOSITY=UVM_HIGH", UVM_HIGH)
    if ($test$plusargs("USE_ERROR"))
      `uvm_error("HELLO", "an error is counted in the report")
    else if ($test$plusargs("USE_FATAL"))
      `uvm_fatal("HELLO", "a fatal stops the simulation immediately")
    else
      `uvm_warning("HELLO", "a warning is counted in the report")
    if (!no_obj)
      phase.drop_objection(this);             // all objections dropped: run phase ends
  endtask
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("hello_test");
  end
endmodule
