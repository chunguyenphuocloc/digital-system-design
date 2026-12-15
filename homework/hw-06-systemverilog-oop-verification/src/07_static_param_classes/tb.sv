// Example 07: Static Members, Encapsulation & Parameterized Classes
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  class Account;
    local     int    balance;
    protected string owner;
    static    int    num_accounts = 0;

    function new(string who, int init_bal);
      owner   = who;
      balance = init_bal;
      num_accounts++;
    endfunction

    function void deposit(int x);
      if (x > 0) balance += x;
    endfunction

    function bit withdraw(int x);
      if (x > balance) return 1'b0;
      balance -= x;
      return 1'b1;
    endfunction

    function int get_balance();
      return balance;
    endfunction

    static function int total();
      return num_accounts;
    endfunction
  endclass

  class Stack #(type T = int, int DEPTH = 4);
    local T items[$];

    function bit push(T v);
      if (items.size() == DEPTH) return 1'b0;
      items.push_back(v);
      return 1'b1;
    endfunction

    function T pop();
      return items.pop_back();
    endfunction

    function int size();
      return items.size();
    endfunction
  endclass

  Account          acc1, acc2;
  Stack #(int, 4)  si;
  Stack #(string, 2) ss;

  initial begin
    $display("=== Example 07: Static, Encapsulation & Parameterized Classes (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    acc1 = new("Alice", 100);
    acc2 = new("Bob", 50);
    $display("Account::total() = %0d", Account::total());

    acc1.deposit(50);
    $display("after deposit(50)    : acc1 balance = %0d", acc1.get_balance());
    $display("withdraw(30)  -> %0d   : acc1 balance = %0d", acc1.withdraw(30), acc1.get_balance());
    $display("withdraw(500) -> %0d   : acc1 balance = %0d", acc1.withdraw(500), acc1.get_balance());
    // acc1.balance = 1000;  // Uncomment for Experiment E07-X (illegal: local property)

    si = new();
    $display("push 1 (11) -> %0d", si.push(11));
    $display("push 2 (22) -> %0d", si.push(22));
    $display("push 3 (33) -> %0d", si.push(33));
    $display("push 4 (44) -> %0d", si.push(44));
    $display("push 5 (55) -> %0d", si.push(55));
    $display("pop -> %0d, size = %0d", si.pop(), si.size());

    ss = new();
    void'(ss.push("first"));
    void'(ss.push("second"));
    $display("ss.pop() -> %s, size = %0d", ss.pop(), ss.size());
    $finish;
  end
endmodule
