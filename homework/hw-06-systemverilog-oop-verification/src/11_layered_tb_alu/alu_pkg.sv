// Example 11 Package: Layered Self-Checking Testbench for ALU
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
package alu_pkg;
  typedef enum bit [1:0] {ADD = 2'b00, SUB = 2'b01, AND = 2'b10, OR = 2'b11} op_t;

  class alu_txn;
    rand bit [7:0] a, b;
    rand op_t      op;
    logic [8:0]    result;

`ifndef NO_CORNER
    constraint c_corner {
      a dist { 0 := 1, 255 := 1, [1:254] :/ 8 };
      b dist { 0 := 1, 255 := 1, [1:254] :/ 8 };
    }
`endif

    function string sprint();
      return $sformatf("%-3s a=%3d b=%3d", op.name(), a, b);
    endfunction
  endclass

  class generator;
    mailbox #(alu_txn) gen2drv;
    event              done;
    int                num_txns;

    function new(mailbox #(alu_txn) m, int n);
      gen2drv  = m;
      num_txns = n;
    endfunction

    task run();
      repeat (num_txns) begin
        alu_txn t = new();
        if (!t.randomize()) $fatal(1, "alu_txn randomize failed");
        gen2drv.put(t);
      end
      -> done;
    endtask
  endclass

  class driver;
    virtual alu_if     vif;
    mailbox #(alu_txn) gen2drv;
    int                count = 0;

    function new(virtual alu_if v, mailbox #(alu_txn) m);
      vif     = v;
      gen2drv = m;
    endfunction

    task reset();
      vif.rst_n           <= 1'b0;
      vif.drv_cb.valid_in <= 1'b0;
      vif.drv_cb.op       <= 2'b00;
      vif.drv_cb.a        <= 8'd0;
      vif.drv_cb.b        <= 8'd0;
      repeat (2) @(vif.drv_cb);
      vif.rst_n           <= 1'b1;
    endtask

    task run();
      alu_txn t;
      forever begin
        gen2drv.get(t);
        @(vif.drv_cb);
        vif.drv_cb.op       <= t.op;
        vif.drv_cb.a        <= t.a;
        vif.drv_cb.b        <= t.b;
        vif.drv_cb.valid_in <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.valid_in <= 1'b0;
        count++;
      end
    endtask
  endclass

  class monitor;
    virtual alu_if     vif;
    mailbox #(alu_txn) mon2scb_in;
    mailbox #(logic [8:0]) mon2scb_out;

    function new(virtual alu_if v, mailbox #(alu_txn) mi, mailbox #(logic [8:0]) mo);
      vif         = v;
      mon2scb_in  = mi;
      mon2scb_out = mo;
    endfunction

    task run();
      forever begin
        @(vif.mon_cb);
        if (!vif.rst_n) continue;
        if (vif.mon_cb.valid_in) begin
          alu_txn t = new();
          t.op = op_t'(vif.mon_cb.op);
          t.a  = vif.mon_cb.a;
          t.b  = vif.mon_cb.b;
          mon2scb_in.put(t);
        end
        if (vif.mon_cb.valid_out) begin
          mon2scb_out.put(vif.mon_cb.result);
        end
      end
    endtask
  endclass

  class alu_coverage;
    covergroup cg with function sample(bit [7:0] a, bit [7:0] b, op_t op);
      option.per_instance = 1;
      cp_op : coverpoint op;
      cp_a  : coverpoint a { bins zero = {0}; bins max = {255}; bins mid = {[1:254]}; }
      cp_b  : coverpoint b { bins zero = {0}; bins max = {255}; bins mid = {[1:254]}; }
      op_x_a : cross cp_op, cp_a;
    endgroup

    function new();
      cg = new();
    endfunction
  endclass

  class scoreboard;
    mailbox #(alu_txn)     mon2scb_in;
    mailbox #(logic [8:0]) mon2scb_out;
    alu_txn                expected_q[$];
    alu_coverage           cov;
    int                    passed = 0, failed = 0;

    function new(mailbox #(alu_txn) mi, mailbox #(logic [8:0]) mo);
      mon2scb_in  = mi;
      mon2scb_out = mo;
      cov         = new();
    endfunction

    function logic [8:0] predict(alu_txn t);
      case (t.op)
        ADD: return {1'b0, t.a} + {1'b0, t.b};
        SUB: return {1'b0, t.a} - {1'b0, t.b};
        AND: return {1'b0, (t.a & t.b)};
        OR:  return {1'b0, (t.a | t.b)};
      endcase
    endfunction

    task run();
      fork
        forever begin
          alu_txn t;
          mon2scb_in.get(t);
          t.result = predict(t);
          expected_q.push_back(t);
          cov.cg.sample(t.a, t.b, t.op);
        end
        forever begin
          logic [8:0] got;
          alu_txn     exp_t;
          mon2scb_out.get(got);
          wait (expected_q.size() > 0);
          exp_t = expected_q.pop_front();
          if (got === exp_t.result) begin
            passed++;
          end else begin
            failed++;
            $display("  MISMATCH t=%0t | %s | DUT gave %0d, expected %0d",
                     $time, exp_t.sprint(), got, exp_t.result);
          end
        end
      join_none
    endtask

    function void report();
      $display("----------------------------------------------------------------");
      $display(" ALU Scoreboard Report (Chu Nguyen Phuoc Loc - EEEEIU22029)");
      $display("   checked=%0d  passed=%0d  failed=%0d  pending=%0d",
               passed + failed, passed, failed, expected_q.size());
      $display("   coverage: total=%0.1f%%  op=%0.1f%%  a=%0.1f%%  b=%0.1f%%  op_x_a=%0.1f%%",
               cov.cg.get_inst_coverage(), cov.cg.cp_op.get_inst_coverage(),
               cov.cg.cp_a.get_inst_coverage(), cov.cg.cp_b.get_inst_coverage(),
               cov.cg.op_x_a.get_inst_coverage());
      $display("   TEST %s", (failed == 0 && passed > 0 && expected_q.size() == 0) ? "PASSED" : "FAILED");
      $display("----------------------------------------------------------------");
    endfunction
  endclass

  class environment;
    virtual alu_if         vif;
    mailbox #(alu_txn)     gen2drv;
    mailbox #(alu_txn)     mon2scb_in;
    mailbox #(logic [8:0]) mon2scb_out;
    generator              gen;
    driver                 drv;
    monitor                mon;
    scoreboard             scb;
    int                    num_txns;

    function new(virtual alu_if v, int n = 300);
      vif         = v;
      num_txns    = n;
      gen2drv     = new();
      mon2scb_in  = new();
      mon2scb_out = new();
      gen         = new(gen2drv, n);
      drv         = new(v, gen2drv);
      mon         = new(v, mon2scb_in, mon2scb_out);
      scb         = new(mon2scb_in, mon2scb_out);
    endfunction

    task run();
      drv.reset();
      fork
        gen.run();
        drv.run();
        mon.run();
        scb.run();
      join_none
      wait (gen.done.triggered);
      wait (drv.count == num_txns);
      repeat (3) @(vif.mon_cb);
      scb.report();
    endtask
  endclass
endpackage
