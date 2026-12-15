package alu_pkg;
  `include "uvm_macros.svh"
  import uvm_pkg::*;

  typedef enum bit [1:0] {ADD = 2'd0, SUB = 2'd1, AND = 2'd2, OR = 2'd3} op_t;

  // ================================================================ 1. sequence item
  class alu_item extends uvm_sequence_item;
    `uvm_object_utils(alu_item)

    rand bit [7:0] a, b;
    rand op_t      op;
    bit  [8:0]     result;

    function new(string name = "alu_item");
      super.new(name);
    endfunction

    function void do_copy(uvm_object rhs);
      alu_item r;
      if (!$cast(r, rhs)) `uvm_fatal("COPY", "wrong type")
      super.do_copy(rhs);
      a = r.a; b = r.b; op = r.op; result = r.result;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
      alu_item r;
      if (!$cast(r, rhs)) return 0;
      return super.do_compare(rhs, comparer) && a == r.a && b == r.b && op == r.op && result == r.result;
    endfunction

    function string convert2string();
      return $sformatf("%-3s a=%3d b=%3d result=%3d", op.name(), a, b, result);
    endfunction
  endclass

  // ================================================================ 2. sequences & sequencer
  class alu_rand_seq extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_rand_seq)
    int n = 50;
    function new(string name = "alu_rand_seq");
      super.new(name);
    endfunction
    task body();
      repeat (n) begin
        req = alu_item::type_id::create("req");
        start_item(req);                       // wait until the driver asks
        if (!req.randomize()) `uvm_error("SEQ", "randomize failed")
        finish_item(req);                      // send it, wait until driven
      end
    endtask
  endclass

  class alu_corner_seq extends uvm_sequence #(alu_item);   // {0,1,254,255} x {0,1,254,255} x 4 ops = 64 items
    `uvm_object_utils(alu_corner_seq)
    function new(string name = "alu_corner_seq");
      super.new(name);
    endfunction
    task body();
      bit [7:0] v[] = '{8'd0, 8'd1, 8'd254, 8'd255};
      foreach (v[i]) foreach (v[j]) for (int o = 0; o < 4; o++) begin
        req = alu_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with { a == v[i]; b == v[j]; op == op_t'(o); })
          `uvm_error("SEQ", "corner randomize failed")
        finish_item(req);
      end
    endtask
  endclass

  typedef uvm_sequencer #(alu_item) alu_sequencer;

  // ================================================================ 3. driver
  class alu_driver extends uvm_driver #(alu_item);
    `uvm_component_utils(alu_driver)
    virtual alu_if vif;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "vif not set")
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
        @(vif.drv_cb);
        vif.drv_cb.a        <= req.a;
        vif.drv_cb.b        <= req.b;
        vif.drv_cb.op       <= req.op;
        vif.drv_cb.valid_in <= 1;
        @(vif.drv_cb);
        vif.drv_cb.valid_in <= 0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  // ================================================================ 4. monitor
  class alu_monitor extends uvm_monitor;
    `uvm_component_utils(alu_monitor)
    virtual alu_if vif;
    uvm_analysis_port #(alu_item) ap;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      ap = new("ap", this);
      if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "vif not set")
    endfunction

    task run_phase(uvm_phase phase);
      alu_item pending[$];
      alu_item t;
      forever begin
        @(vif.mon_cb);
        if (!vif.rst_n) begin
          pending.delete();
        end else begin
          if (vif.mon_cb.valid_out && pending.size() > 0) begin
            t = pending.pop_front();
            t.result = vif.mon_cb.result;
            ap.write(t);
          end
          if (vif.mon_cb.valid_in) begin
            t = alu_item::type_id::create("t");
            t.a  = vif.mon_cb.a;
            t.b  = vif.mon_cb.b;
            t.op = op_t'(vif.mon_cb.op);
            pending.push_back(t);
          end
        end
      end
    endtask
  endclass

  // ================================================================ 5. agent
  class alu_agent extends uvm_agent;
    `uvm_component_utils(alu_agent)
    alu_sequencer sqr;
    alu_driver    drv;
    alu_monitor   mon;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      mon = alu_monitor::type_id::create("mon", this);
      if (get_is_active() == UVM_ACTIVE) begin
        sqr = alu_sequencer::type_id::create("sqr", this);
        drv = alu_driver::type_id::create("drv", this);
      end
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if (get_is_active() == UVM_ACTIVE)
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
  endclass

  // ================================================================ 6. scoreboard
  class alu_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(alu_scoreboard)
    uvm_analysis_imp #(alu_item, alu_scoreboard) imp;
    int n_pass, n_fail;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      imp = new("imp", this);
    endfunction

    function bit [8:0] predict(alu_item t);
      case (t.op)
        ADD: return {1'b0, t.a} + {1'b0, t.b};
        SUB: return {1'b0, t.a} - {1'b0, t.b};
        AND: return {1'b0, (t.a & t.b)};
        OR:  return {1'b0, (t.a | t.b)};
      endcase
    endfunction

    function void write(alu_item t);
      bit [8:0] exp = predict(t);
      if (t.result === exp) begin
        n_pass++;
        `uvm_info("SCB", {"PASS ", t.convert2string()}, UVM_HIGH)
      end else begin
        n_fail++;
        `uvm_error("SCB", $sformatf("FAIL %s  expected %0d", t.convert2string(), exp))
      end
    endfunction

    function void report_phase(uvm_phase phase);
      `uvm_info("SCB", $sformatf("%0d checked: %0d passed, %0d failed",
                                 n_pass + n_fail, n_pass, n_fail), UVM_NONE)
    endfunction
  endclass

  // ================================================================ 7. coverage
  class alu_coverage extends uvm_subscriber #(alu_item);
    `uvm_component_utils(alu_coverage)
    alu_item t;
    int hit_a[3], hit_b[3], hit_op[4], hit_op_x_a[4][3];

    covergroup cg;
      cp_op : coverpoint t.op;
      cp_a  : coverpoint t.a {
        bins zero = {8'd0};
        bins max  = {8'd255};
        bins mid  = {[8'd1:8'd254]};
      }
      cp_b  : coverpoint t.b {
        bins zero = {8'd0};
        bins max  = {8'd255};
        bins mid  = {[8'd1:8'd254]};
      }
      op_x_a : cross cp_op, cp_a;
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      cg = new();
    endfunction

    function int bin_idx(bit [7:0] x);
      if (x == 8'd0) return 0;
      else if (x == 8'd255) return 2;
      else return 1;
    endfunction

    function void write(alu_item t);
      int ai = bin_idx(t.a);
      int bi = bin_idx(t.b);
      this.t = t;
      cg.sample();
      hit_op[t.op]++;
      hit_a[ai]++;
      hit_b[bi]++;
      hit_op_x_a[t.op][ai]++;
    endfunction

    function void report_phase(uvm_phase phase);
      string miss = "";
      string bname[3] = '{"zero", "mid", "max"};
      for (int o = 0; o < 4; o++) begin
        op_t op_e = op_t'(o);
        for (int b = 0; b < 3; b++) begin
          if (hit_op_x_a[o][b] == 0)
            miss = {miss, (miss == "" ? "" : ", "), $sformatf("<%s,%s>", op_e.name(), bname[b])};
        end
      end
      if (miss == "") miss = "none";
      `uvm_info("COV", $sformatf("coverage %0.1f%%  (cp_op=%0.1f%% cp_a=%0.1f%% cp_b=%0.1f%% op_x_a=%0.1f%%) missing_op_x_a=[%s]",
                cg.get_inst_coverage(), cg.cp_op.get_inst_coverage(),
                cg.cp_a.get_inst_coverage(), cg.cp_b.get_inst_coverage(),
                cg.op_x_a.get_inst_coverage(), miss), UVM_NONE)
    endfunction
  endclass

  // ================================================================ 8. environment
  class alu_env extends uvm_env;
    `uvm_component_utils(alu_env)
    alu_agent      agt;
    alu_scoreboard scb;
    alu_coverage   cov;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agt = alu_agent::type_id::create("agt", this);
      scb = alu_scoreboard::type_id::create("scb", this);
      cov = alu_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agt.mon.ap.connect(scb.imp);
      agt.mon.ap.connect(cov.analysis_export);
    endfunction
  endclass

  // ================================================================ 9. tests
  class alu_base_test extends uvm_test;
    `uvm_component_utils(alu_base_test)
    alu_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = alu_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
      uvm_root::get().print_topology();
    endfunction

    virtual task run_seq(uvm_phase phase);
    endtask

    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      run_seq(phase);
      if (!$test$plusargs("DRAIN0"))
        #50;                                   // #50 = drain time
      phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
      uvm_report_server rs = uvm_report_server::get_server();
      if (rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0 && env.scb.n_pass > 0)
        `uvm_info("RESULT", "*** TEST PASSED ***", UVM_NONE)
      else
        `uvm_info("RESULT", "*** TEST FAILED ***", UVM_NONE)
    endfunction
  endclass

  class alu_random_test extends alu_base_test;   // 200 random items
    `uvm_component_utils(alu_random_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_seq(uvm_phase phase);
      alu_rand_seq seq = alu_rand_seq::type_id::create("seq");
      seq.n = 200;
      seq.start(env.agt.sqr);
    endtask
  endclass

  class alu_full_test extends alu_base_test;     // 100 random + 64 corner items
    `uvm_component_utils(alu_full_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_seq(uvm_phase phase);
      alu_rand_seq   rs = alu_rand_seq::type_id::create("rs");
      alu_corner_seq cs = alu_corner_seq::type_id::create("cs");
      rs.n = 100;
      rs.start(env.agt.sqr);
      cs.start(env.agt.sqr);
    endtask
  endclass
endpackage
