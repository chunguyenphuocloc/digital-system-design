// Example 02: Arrays and Queues
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  function automatic string s(int a[$]);
    string res = "'{";
    foreach (a[i]) begin
      res = {res, $sformatf("%0d", a[i])};
      if (i < a.size() - 1) res = {res, ", "};
    end
    return {res, "}"};
  endfunction

  int fixed_a[4] = '{5, 3, 9, 1};
  int mm[$], found[$];
  int dyn[];
  int q[$];
  int assoc[string];
  string k;
  int pf, pb;

  initial begin
    $display("=== Example 02: Arrays and Queues (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    mm = fixed_a.min();
    $display("fixed_a min = %0d", mm[0]);
    mm = fixed_a.max();
    $display("fixed_a max = %0d, sum = %0d", mm[0], fixed_a.sum());
    fixed_a.sort();
    $display("fixed_a sorted = '{%0d, %0d, %0d, %0d}", fixed_a[0], fixed_a[1], fixed_a[2], fixed_a[3]);
    found = fixed_a.find(x) with (x > 4);
    $display("fixed_a find(x > 4) = %s", s(found));

    dyn = new[3];
    dyn = '{10, 20, 30};
    dyn = new[5](dyn);
    $display("dyn after new[5](dyn) = '{%0d, %0d, %0d, %0d, %0d}", dyn[0], dyn[1], dyn[2], dyn[3], dyn[4]);

    q.push_back(1);
    q.push_back(2);
    q.push_front(0);
    $display("q after push_back(1,2), push_front(0) = %s", s(q));
    q.insert(1, 99);
    $display("q after insert(1, 99)                 = %s", s(q));
    q.push_front(-5);
    q.sort();
    $display("q after push_front(-5) + sort         = %s", s(q));
    pf = q.pop_front();
    pb = q.pop_back();
    $display("pop_front = %0d, pop_back = %0d -> final q = %s", pf, pb, s(q));

    assoc["add"] = 0;
    assoc["sub"] = 1;
    assoc["and"] = 2;
    $display("assoc.exists(\"mul\") = %0d, assoc.num() = %0d", assoc.exists("mul"), assoc.num());
    $write("assoc keys in order:");
    if (assoc.first(k)) do begin
      $write(" %s=%0d", k, assoc[k]);
    end while (assoc.next(k));
    $display("");
    $finish;
  end
endmodule
