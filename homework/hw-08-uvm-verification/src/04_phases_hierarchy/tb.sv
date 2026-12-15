`include "uvm_macros.svh"
import uvm_pkg::*;

class leaf extends uvm_component;           // e.g. a driver or a monitor
  `uvm_component_utils(leaf)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("PHASE", "build   (top-down)", UVM_LOW)
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("PHASE", "connect (bottom-up)", UVM_LOW)
  endfunction
  task run_phase(uvm_phase phase);
    bit no_obj = $test$plusargs("NO_LEAF_OBJ");
    if (!no_obj) phase.raise_objection(this);
    `uvm_info("PHASE", "run     starts (all run_phase tasks run in parallel)", UVM_LOW)
    #($urandom_range(10, 30));
    `uvm_info("PHASE", "run     done", UVM_LOW)
    if (!no_obj) phase.drop_objection(this);
  endtask
  function void report_phase(uvm_phase phase);
    `uvm_info("PHASE", "report", UVM_LOW)
  endfunction
endclass

class agent extends uvm_agent;
  `uvm_component_utils(agent)
  leaf drv, mon;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("PHASE", "build   (top-down)", UVM_LOW)
    drv = leaf::type_id::create("drv", this);
    mon = leaf::type_id::create("mon", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("PHASE", "connect (bottom-up)", UVM_LOW)
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("PHASE", "report", UVM_LOW)
  endfunction
endclass

class env extends uvm_env;
  `uvm_component_utils(env)
  agent agt;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("PHASE", "build   (top-down)", UVM_LOW)
    agt = agent::type_id::create("agt", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("PHASE", "connect (bottom-up)", UVM_LOW)
  endfunction
  function void end_of_elaboration_phase(uvm_phase phase);
    `uvm_info("PHASE", "end_of_elaboration", UVM_LOW)
    uvm_root::get().print_topology();
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("PHASE", "report", UVM_LOW)
  endfunction
endclass

class phase_test extends uvm_test;
  `uvm_component_utils(phase_test)
  env e;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    `uvm_info("PHASE", "build   (top-down)", UVM_LOW)
    e = env::type_id::create("e", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    `uvm_info("PHASE", "connect (bottom-up)", UVM_LOW)
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("PHASE", "report", UVM_LOW)
  endfunction
  function void final_phase(uvm_phase phase);
    `uvm_info("PHASE", "final", UVM_LOW)
  endfunction
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("phase_test");
  end
endmodule
