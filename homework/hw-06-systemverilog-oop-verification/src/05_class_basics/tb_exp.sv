// Example 05: Class Basics, Handles, Shallow Copy & Deep Copy
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  class Packet;
    bit [7:0]  addr;
    bit [31:0] data;
    bit [7:0]  payload[];

    function new(bit [7:0] addr = 0, bit [31:0] data = 0, int len = 2);
      this.addr = addr;
      this.data = data;
      payload = new[len];
      foreach (payload[i]) payload[i] = 8'(8'hA0 + i);
    endfunction

    function bit [7:0] checksum();
      return addr ^ data[31:24] ^ data[23:16] ^ data[15:8] ^ data[7:0];
    endfunction

    function Packet copy();
      copy = new(addr, data, payload.size());
      copy.payload = new[payload.size()](payload);
    endfunction

    function void display(string tag);
      $display("%-26s | addr=%02h data=%08h chk=%02h payload={%02h,%02h,%02h}",
               tag, addr, data, checksum(), payload[0], payload[1], payload[2]);
    endfunction
  endclass

  Packet p1, p2, p3;

  initial begin
    $display("=== Example 05: Class Basics (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    p1 = new(8'h10, 32'h0100_FECA, 3);
    p1.display("p1 initial");

    // Handle copy (alias)
    p2 = p1;
    p2.addr = 8'h20;
    p1.display("p1 (p2.addr changed!)");
    p2.display("p2");

    // Built-in shallow copy
    p3 = new p1;
    p3.payload[0] = 8'h11;
    p1.display("p1 after shallow");
    p3.addr = 8'h30;
    p1.display("p1 after shallow p3.addr");
    p3.display("p3 shallow");

    // Deep copy
    p3 = p1.copy();
    p3.payload[0] = 8'h00;
    p1.display("p1 after deep p3.pay[0]=0");
    p3.display("p3 deep");

    // Garbage collection / lifetime
    p1 = null;
    $display("p1 is null? %0d", (p1 == null));
    p2.display("p2 still alive!");
    $finish;
  end
endmodule
