// Example 12 Package: Layered Self-Checking Testbench for FIFO
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
package fifo_pkg;
  class fifo_txn;
    rand bit       wr, rd;
    rand bit [7:0] data;
    int            wr_pct = 50, rd_pct = 50;

    constraint c_wr { wr dist { 1 := wr_pct, 0 := 100 - wr_pct }; }
    constraint c_rd { rd dist { 1 := rd_pct, 0 := 100 - rd_pct }; }
  endclass

  class fifo_obs;
    bit       wr_en, rd_en, full, empty;
    bit [7:0] din, dout;
    bit [2:0] count;
    time      ts;
  endclass

  class generator;
    mailbox #(fifo_txn) gen2drv;
    function new(mailbox #(fifo_txn) m); gen2drv = m; endfunction

    task run(int n, int wr_pct, int rd_pct);
      repeat (n) begin
        fifo_txn t = new();
        t.wr_pct = wr_pct;
        t.rd_pct = rd_pct;
        if (!t.randomize()) $fatal(1, "fifo_txn randomize failed");
        gen2drv.put(t);
      end
    endtask
  endclass

  class driver;
    virtual fifo_if     vif;
    mailbox #(fifo_txn) gen2drv;
    int                 driven = 0;

    function new(virtual fifo_if v, mailbox #(fifo_txn) m);
      vif = v; gen2drv = m;
    endfunction

    task reset();
      vif.rst_n       <= 1'b0;
      vif.cb.wr_en    <= 1'b0;
      vif.cb.rd_en    <= 1'b0;
      vif.cb.din      <= 8'd0;
      repeat (2) @(vif.cb);
      vif.rst_n       <= 1'b1;
    endtask

    task run();
      fifo_txn t;
      forever begin
        gen2drv.get(t);
        @(vif.cb);
        vif.cb.wr_en <= t.wr;
        vif.cb.rd_en <= t.rd;
        vif.cb.din   <= t.data;
        driven++;
      end
    endtask
  endclass

  class monitor;
    virtual fifo_if     vif;
    mailbox #(fifo_obs) mon2scb;

    function new(virtual fifo_if v, mailbox #(fifo_obs) m);
      vif = v; mon2scb = m;
    endfunction

    task run();
      forever begin
        fifo_obs o;
        @(posedge vif.clk);
        #0;
        if (!vif.rst_n) continue;
        o       = new();
        o.ts    = $time;
        o.wr_en = vif.wr_en;
        o.rd_en = vif.rd_en;
        o.din   = vif.din;
        o.dout  = vif.dout;
        o.full  = vif.full;
        o.empty = vif.empty;
        o.count = vif.count;
        mon2scb.put(o);
      end
    endtask
  endclass

  class scoreboard;
    localparam int DEPTH = 4;
    mailbox #(fifo_obs) mon2scb;
    bit [7:0]           model[$];
    int n_writes = 0, n_reads = 0;
    int flag_errs = 0, data_errs = 0;
    int hit_full = 0, hit_empty = 0;

    function new(mailbox #(fifo_obs) m); mon2scb = m; endfunction

    task run();
      fifo_obs o;
      forever begin
        bit exp_full, exp_empty;
        bit wr_ok, rd_ok;
        mon2scb.get(o);

        exp_full  = (model.size() == DEPTH);
        exp_empty = (model.size() == 0);
        if (exp_full)  hit_full++;
        if (exp_empty) hit_empty++;

        if (o.full !== exp_full || o.empty !== exp_empty || o.count !== 3'(model.size())) begin
          flag_errs++;
          if (flag_errs + data_errs <= 20)
            $display("  FLAG ERR t=%0t | wr=%b rd=%b | DUT(full=%b empty=%b cnt=%0d) EXP(full=%b empty=%b cnt=%0d)",
                     o.ts, o.wr_en, o.rd_en, o.full, o.empty, o.count, exp_full, exp_empty, model.size());
        end

        wr_ok = o.wr_en && !exp_full;
        rd_ok = o.rd_en && !exp_empty;

        if (rd_ok) begin
          bit [7:0] exp_d = model.pop_front();
          n_reads++;
          if (o.dout !== exp_d) begin
            data_errs++;
            if (flag_errs + data_errs <= 20)
              $display("  DATA ERR t=%0t | DUT dout=%02h EXP=%02h (model.size=%0d)",
                       o.ts, o.dout, exp_d, model.size());
          end
        end
        if (wr_ok) begin
          model.push_back(o.din);
          n_writes++;
        end
      end
    endtask

    function void report();
      $display("----------------------------------------------------------------");
      $display(" FIFO Scoreboard Report (Chu Nguyen Phuoc Loc - EEEEIU22029)");
      $display("   writes=%0d  reads=%0d  remaining=%0d  hit_full=%0d  hit_empty=%0d",
               n_writes, n_reads, model.size(), hit_full, hit_empty);
      $display("   flag_errs=%0d  data_errs=%0d", flag_errs, data_errs);
      $display("   TEST %s", (flag_errs == 0 && data_errs == 0 && n_reads > 0) ? "PASSED" : "FAILED");
      $display("----------------------------------------------------------------");
    endfunction
  endclass

  class environment;
    virtual fifo_if     vif;
    mailbox #(fifo_txn) gen2drv;
    mailbox #(fifo_obs) mon2scb;
    generator           gen;
    driver              drv;
    monitor             mon;
    scoreboard          scb;

    function new(virtual fifo_if v);
      vif     = v;
      gen2drv = new();
      mon2scb = new();
      gen     = new(gen2drv);
      drv     = new(v, gen2drv);
      mon     = new(v, mon2scb);
      scb     = new(mon2scb);
    endfunction

    task run();
      drv.reset();
      fork
        drv.run();
        mon.run();
        scb.run();
      join_none
      gen.run(100, 80, 20);  // Phase 1: fill
      gen.run(200, 50, 50);  // Phase 2: random
      gen.run(100, 20, 80);  // Phase 3: drain
      wait (drv.driven == 400);
      repeat (2) @(vif.cb);
      scb.report();
    endtask
  endclass
endpackage
