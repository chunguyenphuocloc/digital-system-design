package alu_ext_pkg;
  `include "uvm_macros.svh"
  import uvm_pkg::*;
  import alu_pkg::*;

  // ================================================================ L1: SUB with a < b (negative/borrow results)
  class alu_sub_seq extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_sub_seq)
    int n = 20;
    function new(string name = "alu_sub_seq");
      super.new(name);
    endfunction
    task body();
      repeat (n) begin
        req = alu_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with { op == SUB; a < b; })
          `uvm_error("SEQ", "alu_sub_seq randomize failed")
        finish_item(req);
      end
    endtask
  endclass

  class alu_sub_test extends alu_base_test;
    `uvm_component_utils(alu_sub_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_seq(uvm_phase phase);
      alu_sub_seq seq = alu_sub_seq::type_id::create("seq");
      seq.n = 20;
      seq.start(env.agt.sqr);
    endtask
  endclass

  // ================================================================ L2: Error-injecting driver (valid_in held 2 cycles)
  class alu_err_driver extends alu_driver;
    `uvm_component_utils(alu_err_driver)
    int item_cnt = 0;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
      vif.rst_n <= 0;
      vif.drv_cb.valid_in <= 0;
      vif.drv_cb.a <= 0;
      vif.drv_cb.b <= 0;
      vif.drv_cb.op <= 0;
      repeat (2) @(vif.drv_cb);
      vif.rst_n <= 1;
      forever begin
        seq_item_port.get_next_item(req);
        item_cnt++;
        @(vif.drv_cb);
        vif.drv_cb.a        <= req.a;
        vif.drv_cb.b        <= req.b;
        vif.drv_cb.op       <= req.op;
        vif.drv_cb.valid_in <= 1;
        if (item_cnt % 5 == 0) begin
          `uvm_info("ERR_DRV", $sformatf("item #%0d: holding valid_in=1 for 2 cycles (%s)", item_cnt, req.convert2string()), UVM_LOW)
          @(vif.drv_cb); // extra cycle with valid_in still 1 -> duplicate transaction!
        end
        @(vif.drv_cb);
        vif.drv_cb.valid_in <= 0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  class alu_err_drv_test extends alu_base_test;
    `uvm_component_utils(alu_err_drv_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      alu_driver::type_id::set_type_override(alu_err_driver::get_type());
      super.build_phase(phase);
    endfunction
    task run_seq(uvm_phase phase);
      alu_rand_seq seq = alu_rand_seq::type_id::create("seq");
      seq.n = 20;
      seq.start(env.agt.sqr);
    endtask
  endclass

  // ================================================================ L4: Passive second agent + second scoreboard
  class alu_dual_env extends alu_env;
    `uvm_component_utils(alu_dual_env)
    alu_agent      agt_passive;
    alu_scoreboard scb2;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(uvm_active_passive_enum)::set(this, "agt_passive", "is_active", UVM_PASSIVE);
      agt_passive = alu_agent::type_id::create("agt_passive", this);
      scb2        = alu_scoreboard::type_id::create("scb2", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agt_passive.mon.ap.connect(scb2.imp);
    endfunction
  endclass

  class alu_dual_test extends alu_base_test;
    `uvm_component_utils(alu_dual_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      alu_env::type_id::set_type_override(alu_dual_env::get_type());
      super.build_phase(phase);
    endfunction
    task run_seq(uvm_phase phase);
      alu_rand_seq seq = alu_rand_seq::type_id::create("seq");
      seq.n = 30;
      seq.start(env.agt.sqr);
    endtask
  endclass

  // ================================================================ L5: Parallel sequences on same sequencer
  class alu_tagged_seq extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_tagged_seq)
    string tag = "S";
    op_t   fixed_op = ADD;
    int    n = 6;
    function new(string name = "alu_tagged_seq");
      super.new(name);
    endfunction
    task body();
      for (int i = 1; i <= n; i++) begin
        req = alu_item::type_id::create($sformatf("%s_%0d", tag, i));
        start_item(req);
        if (!req.randomize() with { op == fixed_op; })
          `uvm_error("SEQ", "tagged randomize failed")
        `uvm_info("FORK_SEQ", $sformatf("[%s #%0d] granted & driving %s", tag, i, req.convert2string()), UVM_LOW)
        finish_item(req);
      end
    endtask
  endclass

  class alu_fork_test extends alu_base_test;
    `uvm_component_utils(alu_fork_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_seq(uvm_phase phase);
      alu_tagged_seq sA = alu_tagged_seq::type_id::create("sA");
      alu_tagged_seq sB = alu_tagged_seq::type_id::create("sB");
      sA.tag = "SEQ_A"; sA.fixed_op = ADD; sA.n = 6;
      sB.tag = "SEQ_B"; sB.fixed_op = SUB; sB.n = 6;
      fork
        sA.start(env.agt.sqr);
        sB.start(env.agt.sqr);
      join
    endtask
  endclass
endpackage
