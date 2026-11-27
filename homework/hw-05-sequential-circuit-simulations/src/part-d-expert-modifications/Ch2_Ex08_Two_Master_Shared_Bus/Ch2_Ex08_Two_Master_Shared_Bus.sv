`timescale 1ns/1ns
// =============================================================================
//  DSD Homework 5 — Part D Expert Modification Task
//  Student : Chu Nguyen Phuoc Loc 
// =============================================================================
`define STUDENT_NAME "Chu Nguyen Phuoc Loc"
`define STUDENT_ID   "PLACEHOLDER_ID"
`define ID_NUM       12345
`define ID_SEED      45

// Chapter 2 (Ex. 8): 2-Master Shared Bidirectional Bus with Priority Arbiter
module bidir_1bit (input i, input t, inout bus, output o);
  assign bus = t ? i : 1'bz;
  assign o   = bus;
endmodule

module shared_bus_2master (input i1, input req1, input i2, input req2,
                           output en1, output en2, inout bus, output o1, output o2);
  assign en1 = req1;
  assign en2 = req2 & ~req1; // Arbiter prevents simultaneous enable (no bus contention X)
  bidir_1bit m1 (.i(i1), .t(en1), .bus(bus), .o(o1));
  bidir_1bit m2 (.i(i2), .t(en2), .bus(bus), .o(o2));
endmodule

module tb;
  reg i1, req1, i2, req2;
  wire en1, en2, bus, o1, o2;
  integer errors = 0;
  shared_bus_2master dut (.i1(i1), .req1(req1), .i2(i2), .req2(req2),
                          .en1(en1), .en2(en2), .bus(bus), .o1(o1), .o2(o2));
  initial begin
    $display("=== Part D Ch2 Ex08: 2-Master Shared Bus with Arbiter (Chu Nguyen Phuoc Loc PLACEHOLDER_ID) ===");
    req1=1; i1=1; req2=0; i2=0; #10;
    $display("req1=%b i1=%b req2=%b i2=%b | en1=%b en2=%b bus=%b", req1, i1, req2, i2, en1, en2, bus);
    req1=0; i1=1; req2=1; i2=0; #10;
    $display("req1=%b i1=%b req2=%b i2=%b | en1=%b en2=%b bus=%b", req1, i1, req2, i2, en1, en2, bus);
    req1=1; i1=1; req2=1; i2=0; #10;
    $display("req1=%b i1=%b req2=%b i2=%b | en1=%b en2=%b bus=%b (no contention!)", req1, i1, req2, i2, en1, en2, bus);
    if (bus === 1'bx) errors = errors + 1;
    $display("RESULT [%s %s] PartD_Ch2_Ex08: %0d mismatches -> %s", `STUDENT_NAME, `STUDENT_ID, errors, (errors==0)?"PASS":"FAIL");
    $finish;
  end
endmodule
