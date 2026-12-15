`include "uvm_macros.svh"
import uvm_pkg::*;

interface tiny_if (input logic clk);
  logic [7:0] data;
  logic       valid;
endinterface

class sample extends uvm_sequence_item;
  `uvm_object_utils(sample)
  bit [7:0] value;
  function new(string name = "sample");
    super.new(name);
  endfunction
endclass

class mon extends uvm_monitor;
  `uvm_component_utils(mon)
  virtual tiny_if vif;
  uvm_analysis_port #(sample) ap;                          // the "radio transmitter"
  int n_samples;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual tiny_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "no virtual interface")
    if (!uvm_config_db#(int)::get(this, "", "n_samples", n_samples))
      n_samples = 3;                                       // default
    `uvm_info("CFG", $sformatf("n_samples = %0d", n_samples), UVM_LOW)
  endfunction

  task run_phase(uvm_phase phase);
    sample s;
    phase.raise_objection(this);
    repeat (n_samples) begin
      @(posedge vif.clk iff vif.valid);
      s = sample::type_id::create("s");
      s.value = vif.data;
      ap.write(s);                                         // non-blocking broadcast
    end
    #1;                                                    // let summer's FIFO thread consume last sample
    phase.drop_objection(this);
  endtask
endclass

class printer extends uvm_subscriber #(sample);            // listener 1: write() is called directly
  `uvm_component_utils(printer)
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void write(sample t);
    `uvm_info("PRINT", $sformatf("got %0d", t.value), UVM_LOW)
  endfunction
endclass

class summer extends uvm_component;                        // listener 2: analysis FIFO + own thread
  `uvm_component_utils(summer)
  uvm_tlm_analysis_fifo #(sample) fifo;
  int total = 0;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
  endfunction
  task run_phase(uvm_phase phase);
    sample s;
    forever begin
      fifo.get(s);
      total += s.value;
    end
  endtask
  function void report_phase(uvm_phase phase);
    `uvm_info("SUM", $sformatf("total = %0d", total), UVM_LOW)
  endfunction
endclass

class gt5_counter extends uvm_subscriber #(sample);        // Q4 listener 3: counts samples > 5
  `uvm_component_utils(gt5_counter)
  int count = 0;
  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
  function void write(sample t);
    if (t.value > 5) count++;
  endfunction
  function void report_phase(uvm_phase phase);
    `uvm_info("GT5", $sformatf("samples > 5 = %0d", count), UVM_LOW)
  endfunction
endclass

class cfg_test extends uvm_test;
  `uvm_component_utils(cfg_test)
  mon         m;
  printer     p;
  summer      s;
  gt5_counter c;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if ($test$plusargs("WRONG_PATH"))
      uvm_config_db#(int)::set(this, "mm", "n_samples", 4); // Q3 experiment: wrong child path
    else
      uvm_config_db#(int)::set(this, "m", "n_samples", 4);  // only for the child "m"
    m = mon::type_id::create("m", this);
    p = printer::type_id::create("p", this);
    s = summer::type_id::create("s", this);
    if ($test$plusargs("ADD_GT5"))
      c = gt5_counter::type_id::create("c", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    m.ap.connect(p.analysis_export);                        // one port ...
    m.ap.connect(s.fifo.analysis_export);                   // ... many listeners
    if ($test$plusargs("ADD_GT5"))
      m.ap.connect(c.analysis_export);                      // Q4: third listener
  endfunction
endclass

module tb;
  logic clk = 0;
  always #5 clk = ~clk;

  tiny_if tif(clk);

  always @(negedge clk) begin
    tif.valid <= ($urandom_range(0, 1) == 1);
    tif.data  <= 8'($urandom_range(1, 9));
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    tif.valid = 0;
    tif.data  = 0;
    if (!$test$plusargs("NO_VIF"))
      uvm_config_db#(virtual tiny_if)::set(null, "uvm_test_top.*", "vif", tif);
    run_test("cfg_test");
  end
endmodule
