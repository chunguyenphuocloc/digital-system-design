// Example 01: SystemVerilog Data Types
// Student: Chu Nguyen Phuoc Loc | ID: EEEEIU22029
module tb;
  typedef enum logic [1:0] {IDLE, READ, WRITE, DONE} state_t;
  typedef struct packed {
    logic [7:0] data;
    logic [3:0] opcode;
  } instr_t;

  logic [3:0]   l4;
  bit   [3:0]   b4;
  byte          s8;
  byte unsigned u8;
  state_t       st;
  instr_t       instr;
  string        name;

  initial begin
    $display("=== Example 01: Data Types (Chu Nguyen Phuoc Loc - EEEEIU22029) ===");
    l4 = 4'b1010;
    b4 = 4'b1010;
    $display("l4 = %b (4-state), b4 = %b (2-state)", l4, b4);

    s8 = 8'hFF;
    u8 = 8'hFF;
    $display("8'hFF as byte (signed) = %0d, as byte unsigned = %0d", s8, u8);

    $display("widths (bits): byte=%0d shortint=%0d int=%0d longint=%0d",
             $bits(byte'(0)), $bits(shortint'(0)), $bits(int'(0)), $bits(longint'(0)));

    s8 = 127;
    s8++;
    $display("byte 127 + 1 = %0d", s8);

    st = IDLE;
    for (int i = 0; i < 4; i++) begin
      $display("enum step %0d: %s (%0d)", i, st.name(), st);
      st = st.next();
    end

    instr = '{opcode: 4'hA, data: 8'h3C};
    $display("instr (packed struct {opcode, data}) = %h (%0d bits)", instr, $bits(instr));

    name = "systemverilog";
    $display("name = %s, len = %0d, upper = %s", name, name.len(), name.toupper());
    $display("name.substr(0, 5) = %s", name.substr(0, 5));
    $display("concat {name, \"_tb\"} = %s", {name, "_tb"});
    $finish;
  end
endmodule
