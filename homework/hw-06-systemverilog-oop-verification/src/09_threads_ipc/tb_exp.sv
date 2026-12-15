// Example 09: Threads & Inter-Process Communication (fork, semaphore, mailbox, event)
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
`timescale 1ns/1ns
module tb;
  mailbox #(int) mbx = new(1);
  semaphore      bus = new(2);
  event          done_ev;

  task automatic delay_print(string who, int d);
    #d;
    $display("  t=%2t ns | thread %s finished (after %0d ns)", $time, who, d);
  endtask

  initial begin
    $display("=== Example 09: Threads & IPC (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");

    // 1. fork ... join (t = 0 -> 10)
    fork
      delay_print("A", 5);
      delay_print("B", 10);
    join
    $display("  t=%2t ns | after fork..join", $time);

    // 2. fork ... join_any + wait fork (t = 10 -> 15 -> 20)
    fork
      delay_print("C", 5);
      delay_print("D", 10);
    join_any
    $display("  t=%2t ns | after fork..join_any (waiting for remaining child)", $time);
    wait fork;
    $display("  t=%2t ns | after wait fork", $time);

    // 3. fork ... join_none + #6 (t = 20 -> 26, E ends at 25)
    fork
      delay_print("E", 5);
    join_none
    $display("  t=%2t ns | right after fork..join_none", $time);
    #6;
    $display("  t=%2t ns | after #6", $time);

    // 4. Semaphore (t = 26 -> 36 -> 46)
    fork
      begin : T1
        bus.get(1);
        $display("  t=%2t ns | T1 acquired bus", $time);
        #10;
        $display("  t=%2t ns | T1 releasing bus", $time);
        bus.put(1);
      end
      begin : T2
        #1;
        bus.get(1);
        $display("  t=%2t ns | T2 acquired bus", $time);
        #10;
        $display("  t=%2t ns | T2 releasing bus", $time);
        bus.put(1);
      end
    join

    // 5. Bounded mailbox (size 2) + event (starts at t = 46)
    fork
      begin : producer
        for (int i = 1; i <= 4; i++) begin
          mbx.put(i * 100);
          $display("  t=%2t ns | producer put %0d (mbx.num=%0d)", $time, i * 100, mbx.num());
        end
      end
      begin : consumer
        int v;
        repeat (4) begin
          #7;
          mbx.get(v);
          $display("  t=%2t ns | consumer got %0d", $time, v);
        end
        -> done_ev;
      end
    join_none

    @(done_ev);
    $display("  t=%2t ns | parent received done_ev -> PASS", $time);
    $finish;
  end
endmodule
