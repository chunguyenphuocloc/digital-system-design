`include "uvm_macros.svh"
import uvm_pkg::*;

typedef enum bit [1:0] {ADD, SUB, AND, OR} op_t;

class alu_item extends uvm_sequence_item;
  `uvm_object_utils(alu_item)                 // objects: no parent

  rand bit [7:0] a, b;
  rand op_t      op;
  bit  [8:0]     result;

  constraint c_sub { op == SUB -> a >= b; }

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
    if ($test$plusargs("OMIT_RESULT_CMP"))
      return super.do_compare(rhs, comparer) && a == r.a && b == r.b && op == r.op;
    else
      return super.do_compare(rhs, comparer) && a == r.a && b == r.b && op == r.op && result == r.result;
  endfunction

  function string convert2string();
    return $sformatf("%-3s a=%3d b=%3d result=%3d", op.name(), a, b, result);
  endfunction
endclass

class item_test extends uvm_test;
  `uvm_component_utils(item_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    alu_item t1, t2;
    bit ok1, ok2;
    phase.raise_objection(this);
    t1 = alu_item::type_id::create("t1");
    repeat (3) begin
      if (!t1.randomize()) `uvm_error("ITEM", "randomize failed")
      `uvm_info("ITEM", t1.convert2string(), UVM_LOW)
    end
    if (!t1.randomize() with { op == SUB; a == 10; })
      `uvm_error("ITEM", "inline randomize failed")
    `uvm_info("ITEM", {"constrained: ", t1.convert2string()}, UVM_LOW)
    if (!$cast(t2, t1.clone())) `uvm_fatal("CLONE", "cast failed")
    ok1 = t2.compare(t1);
    `uvm_info("CMP", $sformatf("t2.compare(t1) after clone = %0b", ok1), UVM_LOW)
    if ($test$plusargs("OMIT_RESULT_CMP")) begin
      t2.result = 5;
      `uvm_info("CMP", $sformatf("after t2.result=5: t1=(%s) t2=(%s)", t1.convert2string(), t2.convert2string()), UVM_LOW)
    end else begin
      t2.b++;
    end
    ok2 = t2.compare(t1);
    `uvm_info("CMP", $sformatf("t2.compare(t1) after edit  = %0b", ok2), UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("item_test");
  end
endmodule
