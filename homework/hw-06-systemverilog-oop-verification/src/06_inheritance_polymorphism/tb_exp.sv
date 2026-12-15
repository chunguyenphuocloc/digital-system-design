// Example 06: Inheritance, Polymorphism & $cast
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  class Transaction;
    static int count = 0;
    int        id;
    rand bit [7:0] a, b;

    function new();
      id = count++;
    endfunction

    function string kind(); // virtual REMOVED in base class
      return "Add";
    endfunction

    virtual function bit [8:0] expected();
      return {1'b0, a} + {1'b0, b};
    endfunction

    function void print();
      $display("id=%0d | kind=%-4s | a=%3d b=%3d | expected=%3d", id, kind(), a, b, expected());
    endfunction
  endclass

  class SubTransaction extends Transaction;
    constraint c_pos { a >= b; }

    function new();
      super.new();
    endfunction

    virtual function string kind();
      return "Sub";
    endfunction

    virtual function bit [8:0] expected();
      return 9'(a - b);
    endfunction
  endclass

  class ErrTransaction extends Transaction;
    bit inject_error = 1'b1;

    virtual function string kind();
      return "Err";
    endfunction

    virtual function bit [8:0] expected();
      return super.expected() + (inject_error ? 9'd1 : 9'd0);
    endfunction
  endclass

  Transaction    t, list[$];
  SubTransaction s;
  ErrTransaction e, e_cast;

  initial begin
    $display("=== Example 06: Inheritance & Polymorphism (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    t = new(); s = new(); e = new();
    list = '{t, s, e};

    foreach (list[i]) begin
      if (!list[i].randomize()) $fatal(1, "randomize failed");
      list[i].print();
    end

    if ($cast(e_cast, list[2]))
      $display("$cast(e, list[2]) SUCCEEDED: id=%0d kind=%s inject_error=%0d",
               e_cast.id, e_cast.kind(), e_cast.inject_error);
    else
      $display("$cast(e, list[2]) FAILED");

    if (!$cast(e_cast, list[1]))
      $display("$cast(e, list[1]) FAILED as expected (list[1] is SubTransaction, not ErrTransaction)");
    else
      $display("$cast(e, list[1]) UNEXPECTEDLY SUCCEEDED");

    $finish;
  end
endmodule
