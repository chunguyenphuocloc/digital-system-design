# DSD Homework 5 — Part A: Complete Read & Analyse Solutions (Examples 1–61)
**Student Name:** Chu Nguyen Phuoc Loc  
**Simulation Parameters:** `ID_NUM = 12345`, `ID_SEED = 45` (re-simulated with placeholder ID)
**Course:** Digital System Design (DSD) — Instructor: Vo Minh Thanh, M.Eng

---

## Chapter 1

### Example 01: `dff_pos` — D flip-flop with synchronous set
Boolean Equation & Truth Table: In the gate model (dff_pos_gate), the 2-input OR gate g0 computes d_in = d | s (d_in = d + s) and feeds the D input of the positive-edge flip-flop dff_p u0. Next-state truth table for (s, d) -> q(t+1) at posedge clk: (s=0, d=0) -> q(t+1)=0; (s=0, d=1) -> q(t+1)=1; (s=1, d=0) -> q(t+1)=1; (s=1, d=1) -> q(t+1)=1. Because s is gated into d_in before the D input of dff_p, s is evaluated only on the rising clock edge (synchronous set with priority over d).

### Example 02: `dff_neg` — D flip-flop with negative-edge clock
Negative-Edge Triggering: In dsd_cells.v, primitive dff_n uses 'always @(negedge clk) q <= d;', whereas dff_p uses 'always @(posedge clk) q <= d;'. Consequently, the output q in dff_neg updates only on the falling (1 -> 0) transition of clk. On the DE2 board where KEY[0] is active-low (clk = ~KEY[0]), pressing KEY[0] drives clk 0->1 (rising edge) and releasing KEY[0] drives clk 1->0 (falling edge), so q updates when KEY[0] is released.

### Example 03: `dff_areset` — D flip-flop with asynchronous reset
Asynchronous vs. Synchronous Reset: The sensitivity list is 'always @(posedge clk or posedge clr)', which includes posedge clr. Unlike Example 1 (where s is only sampled at posedge clk), asserting clr = 1 immediately forces q <= 1'b0 in zero clock cycles without waiting for a rising edge of clk. In the gate model, this maps directly to the dedicated asynchronous clear pin (.clr(clr)) of the dff_pc primitive cell.

### Example 04: `dff_aset` — D flip-flop with asynchronous preset
Asynchronous Preset & Priority: When pre transitions 0 -> 1 between clock edges, the sensitivity list '@(posedge clk or posedge pre)' triggers immediately and forces q <= 1'b1 asynchronously. Because 'if (pre) q <= 1'b1; else q <= d;' checks pre first, pre overrides clk and d whenever pre = 1 (even if a rising clock edge occurs while d = 0). In hardware (dff_ps), the async preset line directly sets the internal cross-coupled master-slave latch to logic 1.

### Example 05: `reg8_ce` — 8-bit register with clock enable
1-Bit Cell Architecture & MUX Equation: Each bit i (i = 0..7) consists of a 2-to-1 multiplexer (mux2_cell) driving the D input of a positive-edge flip-flop (dff_pc). When ce = 0, the MUX selects the feedback wire q[i] (hold); when ce = 1, the MUX selects the external input d[i] (load). The Boolean equation of the MUX output driving the D-FF is: d_in[i] = (~ce & q[i]) | (ce & d[i]).

### Example 06: `latch_1bit` — 1-bit level-sensitive D latch
Latch Inference & FPGA Hazard: In latch_1bit_behav, 'always @(g or d) if (g) q <= d;' omits the 'else' branch in a level-sensitive block. To preserve the old value of q when g = 0, the synthesis tool must infer a level-sensitive transparent D latch (dlatch_p) instead of combinational logic. Unintended latches are dangerous in FPGAs because while g = 1 the path is transparent (combinational glitches and race conditions pass directly through), and static timing analysis (STA) cannot easily close setup/hold timing across transparent latch loops.

## Chapter 2

### Example 07: `tristate_1bit` — 1-bit tri-state buffer (bufif0)
Truth Table & 4-State Comparison: For bufif0(o, i, t), the output is enabled when control t = 0 and high-impedance when t = 1. 4-row truth table (i, t) -> o: (0, 0) -> 0; (1, 0) -> 1; (0, 1) -> Z; (1, 1) -> Z. In Verilog, the logical equality operator (==) evaluates to 1'bx (unknown) whenever either operand contains Z or X, causing 'if (o == 1'bz)' to fail; the case-equality operator (===) performs an exact bit-for-bit 4-state comparison in {0, 1, x, z} and returns 1'b1 when both sides are Z.

### Example 08: `bidir_1bit` — 1-bit bidirectional buffer
Bidirectional Bus Resolution & Contention: The shared net io is driven by the chip's tri-state buffer bufif1(io, i, t) when t = 1 and by the external stimulus when t = 0. When t = 0 (input mode), the chip driver is Z so the external driver io_ext cleanly determines io and o = io_ext. When t = 1 (output mode), the chip drives i onto io; if the external world simultaneously drives the opposite logic level (e.g., chip drives i = 1 with t = 1 while external driver forces 0 without tri-stating), multi-driver resolution produces contention (1'bx).

## Chapter 3

### Example 09: `cnt_up_aclr` — 8-bit unsigned up counter with asynchronous clear
Wrap-Around & Gate-Level Structure: An 8-bit unsigned up counter counts from 8'h00 (0) to 8'hFF (255). Starting from 8'hFF, exactly 1 rising clock edge wraps the counter from 8'hFF back to 8'h00 (and 256 rising clock edges complete a full cycle 8'h00 -> 8'hFF -> 8'h00). In cnt_up_aclr_gate, the incrementer q + 8'd1 is built from a ripple-carry chain of eight 1-bit full-adder cells (fa_cell fa0..fa7 with b = 8'h01, ci = 0) whose sum[7:0] outputs feed eight dff_pc flip-flops with asynchronous clear clr.

### Example 10: `cnt_down_sset` — 8-bit down counter with synchronous set
Synchronous Set & Down-Count Sequence: Because s is inside 'always @(posedge clk)' (not in the sensitivity list), asserting s = 1 sets q <= 8'hFF synchronously on the next rising clock edge. In cnt_down_sset_gate, subtracting 1 is implemented as adding 8'hFF (all ones, two's complement -1) via eight fa_cell instances, followed by eight 2-input OR gates (d_in[i] = dec[i] | s) driving dff_p flip-flops. After s = 1 sets q = 8'hFF, releasing s = 0 produces the next 4 states: 8'hFE (254) -> 8'hFD (253) -> 8'hFC (252) -> 8'hFB (251).

### Example 11: `cnt_up_aload` — 8-bit up counter with asynchronous parallel load
Asynchronous Parallel Load vs. Synchronous Load: In Example 11, the sensitivity list is 'always @(posedge clk or posedge aload)', so asserting aload = 1 immediately loads q <= d[7:0] asynchronously without waiting for clk. In contrast, Example 12 has 'always @(posedge clk)' only, so sload = 1 waits for the next rising clock edge. In FPGA hardware, asynchronous parallel load (where load data d[7:0] is a variable bus) requires configuring flip-flops with asynchronous preset/clear gates per bit (pre_i = aload & d[i], clr_i = aload & ~d[i]), which consumes extra LUT routing compared to synchronous load.

### Example 12: `cnt_up_sload` — 8-bit up counter with synchronous parallel load
Synchronous Parallel Load MUX Architecture: In cnt_up_sload_gate, each bit i (i = 0..7) places a 2-to-1 multiplexer (mux2_cell m_i) directly in front of the D input of dff_p f_i. Input d0 of the MUX receives the ripple-carry incrementer bit inc[i] = (q + 1)[i], input d1 receives the parallel load bit d[i], and the select pin is driven by sload. Boolean equation for each D-FF input: d_in[i] = (~sload & inc[i]) | (sload & d[i]).

### Example 13: `cnt_up_ce_aclr` — 8-bit up counter with clock enable and async clear
Control Priority (clr vs. ce): In 'always @(posedge clk or posedge clr) if (clr) q <= 8'h00; else if (ce) q <= q + 1;', clr is evaluated first and is in the asynchronous sensitivity list, giving clr absolute highest priority over ce. Complete next-state table for (clr, ce) -> q_next: (clr=1, ce=0) -> 8'h00 (immediate async clear); (clr=1, ce=1) -> 8'h00 (immediate async clear); (clr=0, ce=0) -> q (hold current count on posedge clk); (clr=0, ce=1) -> q + 8'd1 (increment on posedge clk).

### Example 14: `cnt_updown` — 8-bit reversible up/down counter
Unified Adder/Subtractor Hardware for Up/Down Counter: In two's-complement arithmetic, +1 is 8'b0000_0001 and -1 is 8'b1111_1111. Notice that bit 0 of the second operand is always 1'b1 (ci = 0, b[0] = 1), while bits 7..1 of the second operand are 7'b000_0000 when up_down = 1 (+1) and 7'b111_1111 when up_down = 0 (-1). Therefore, a single 8-bit ripple-carry adder (fa0..fa7) computes both q + 1 and q - 1 simply by connecting b[0] = 1'b1 and b[7:1] = {7{~up_down}}.

### Example 15: `cnt_signed` — 8-bit signed up counter with asynchronous clear
Signed vs. Unsigned 8-Bit Binary Counter Hardware: At the bit and gate level, two's-complement signed addition (q + 8'sd1) and unsigned binary addition (q + 8'd1) are 100% identical! Both use the exact same 8 full-adder cells and 8 D flip-flops; the 'signed' keyword only changes how Verilog interprets the bit vector in relational comparisons ($signed), sign extension, and $display("%d"). When q = 8'b0111_1111 (+127), the next rising clock edge produces 8'b1000_0000, which is -128 in 8-bit signed two's complement (signed overflow from +127 to -128).

### Example 16: `cnt_int` — 8-bit up counter modelled with integer
Integer Counter Bit-Width & Synthesis: A Verilog 'integer' variable is a 32-bit signed reg by default. Because only the lower 8 bits are wired to the module output port ('output [7:0] q; assign q = cnt[7:0];') and the upper 24 bits cnt[31:8] do not affect any lower bit or any output port, the synthesis tool's dead-logic (dangling-register) optimization trims bits [31:8] and synthesizes the exact same 8 flip-flops and 8-bit incrementer as Example 9.

### Example 17: `accum_signed` — 8-bit signed accumulator with 4-bit signed input
Sign Extension & 3-Cycle Trace: Because d is declared as 'input signed [3:0] d' and q is 'output reg signed [7:0] q', Verilog sign-extends the 4-bit two's-complement input d[3:0] to 8 bits by replicating its sign bit d[3] four times into bits [7:4]: d_ext[7:0] = {{4{d[3]}}, d[3:0]}. For d = 4'b1101 (-3), the sign bit is d[3] = 1, so d_ext = 8'b1111_1101 (-3 = 8'hFD). Starting from q = 8'h00 (0): Clock 1: q = 0 + (-3) = -3 (8'b1111_1101 = 8'hFD); Clock 2: q = -3 + (-3) = -6 (8'b1111_1010 = 8'hFA); Clock 3: q = -6 + (-3) = -9 (8'b1111_0111 = 8'hF7).

## Chapter 4

### Example 18: `sreg_8bit` — 8-bit serial-in serial-out shift register
8-Bit SISO Latency & Assignment Semantics: The shift register chains 8 positive-edge flip-flops tmp[0] -> tmp[1] -> ... -> tmp[7] with so = tmp[7]. A bit applied at si is captured into tmp[0] on clock edge 1, tmp[1] on edge 2, ..., and reaches tmp[7] (so) after exactly 8 rising clock edges. If blocking assignment '=' were used across separate flip-flop blocks or in bit-by-bit order (tmp[1]=tmp[0]; tmp[2]=tmp[1]; ...), every stage would overwrite the next in the same clock edge, collapsing the 8-stage shift register into a single 1-clock flip-flop! Non-blocking '<=' ensures all right-hand sides are sampled before any flip-flop updates.

### Example 19: `sreg_32bit` — 32-bit serial-in serial-out shift register
32-Bit SISO Latency & FPGA SRL Inference: Since tmp[31:0] has 32 cascaded flip-flop stages and neither reset nor parallel read of intermediate bits tmp[30:0] is present, the input bit at si appears at so = tmp[31] after 32 rising clock edges. On Xilinx FPGAs, a reset-free shift register is packed into a single LUT shift-register primitive (two SRL16E or one SRLC32E LUT) instead of 32 separate flip-flops; on Altera Cyclone II/IV, Quartus packs long shift chains into M4K/M9K RAM-based shift-register megafunctions (altshift_taps) or LE register chains.

### Example 20: `sreg_ce` — 8-bit SISO shift register with clock enable
Clock-Enable Shift Cell: When ce = 0, every flip-flop in tmp[7:0] recirculates its own current output (tmp[i] <= tmp[i]), freezing the shift register and holding so = tmp[7] constant across any number of clock edges. For stage i (with tmp[-1] = si), the gate model places a 2-to-1 MUX (mux2_cell) in front of dff_p fi with Boolean equation: d_in[i] = (~ce & tmp[i]) | (ce & tmp[i-1]).

### Example 21: `sreg_apreset` — 8-bit SISO shift register with asynchronous preset
Asynchronous Preset Shift Register: Because 'posedge s' is in the sensitivity list '@(posedge clk or posedge s)', asserting s = 1 immediately sets all 8 stages tmp[7:0] <= 8'b1111_1111 (8'hFF) asynchronously, driving so = 1'b1 immediately. Once s returns to 0 and si = 0 is held, each rising clock edge shifts a 0 into tmp[0] and shifts the 1s left: so = tmp[7] remains 1 for 7 more clock edges (while bits tmp[6]..tmp[0] shift out) and drops to 0 on the 8th rising clock edge.

### Example 22: `sreg_sset` — 8-bit SISO shift register with synchronous set
Synchronous Set vs. Asynchronous Preset: In Example 22, the sensitivity list is 'always @(posedge clk)' only, so asserting s = 1 between clock edges has zero effect until the next rising edge of clk. In the gate model (sreg_sset_gate), each stage i uses a standard dff_p preceded by a 2-input OR gate: d_in[0] = si | s and d_in[i] = tmp[i-1] | s (for i = 1..7), whereas Example 21 wired s directly to the asynchronous .pre(s) pin of eight dff_ps flip-flops.

### Example 23: `sreg_sipo` — 8-bit serial-in parallel-out (SIPO) shift register
SIPO Shift Direction & Byte Assembly: The concatenation 'po <= {po[6:0], si};' shifts existing bits toward the MSB (po[7] <= po[6] <= ... <= po[0] <= si), so the serial input si enters at the LSB (po[0]) and shifts left. Therefore, the first bit shifted in at clock 1 ends up at po[7] (MSB) after 8 clocks, meaning the byte must be transmitted MSB-first. To load po = 8'hA5 (1010_0101) after 8 rising clock edges, drive si across clocks 1..8 with the sequence: 1, 0, 1, 0, 0, 1, 0, 1.

### Example 24: `sreg_piso` — 8-bit parallel-in serial-out (PISO) shift register
PISO Parallel Load & Serial Shift-Out: When aload = 1, the register asynchronously loads the 8-bit parallel word tmp <= d[7:0], and the MSB d[7] appears immediately on the combinational output wire so = tmp[7]. When aload = 0, each rising clock edge shifts left and fills the vacated LSB tmp[0] with 1'b0 ('tmp <= {tmp[6:0], 1'b0};'). Consequently, after 8 rising clock edges with aload = 0, all 8 bits of d[7:0] have been shifted out MSB-first and tmp[7:0] becomes 8'h00.

### Example 25: `sreg_rotating` — 8-bit Johnson (twisted-ring) counter
Johnson (Twisted-Ring) Counter Sequence & Period: In sreg_rotating, the inverted MSB ~q[7] is fed back into the LSB q[0] ('q <= {q[6:0], ~q[7]}'). Starting from the preset state q = 8'hFF (1111_1111) after s = 1, the next 8 states on rising clock edges are: (1) 8'b1111_1110 (8'hFE), (2) 8'b1111_1100 (8'hFC), (3) 8'b1111_1000 (8'hF8), (4) 8'b1111_0000 (8'hF0), (5) 8'b1110_0000 (8'hE0), (6) 8'b1100_0000 (8'hC0), (7) 8'b1000_0000 (8'h80), (8) 8'b0000_0000 (8'h00) (followed by 01, 03, 07, 0F, 1F, 3F, 7F, FF). The period is 2N = 16 states (8 shifts filling 0s + 8 shifts filling 1s) rather than 2^8 = 256 because only contiguous blocks of 1s and 0s are reachable from 8'hFF; the remaining 240 states form separate disjoint cycles.

## Chapter 5

### Example 26: `mux4_if` — 4-to-1 multiplexer (if-else)
4-to-1 MUX Sum-of-Products & Gate Tree: The canonical Sum-of-Products (SOP) Boolean equation is: o = (~s[1] & ~s[0] & a) | (~s[1] & s[0] & b) | (s[1] & ~s[0] & c) | (s[1] & s[0] & d). In mux4_if_gate, this is built as a two-level binary tree of three 2-to-1 MUX cells (mux2_cell): Stage 1 uses s[0] to select w0 = s[0] ? b : a (m0) and w1 = s[0] ? d : c (m1); Stage 2 uses s[1] to select o = s[1] ? w1 : w0 (m2).

### Example 27: `mux4_case` — 4-to-1 multiplexer (case statement)
if-else Chain vs. Parallel case Statement: In Example 26, 'if (s==00) ... else if (s==01) ...' describes a priority cascade of three 2-to-1 MUXes, whereas Example 27's 'case (s)' describes four mutually exclusive parallel branches. Because thefour select patterns {00, 01, 10, 11} are mutually exclusive and exhaustive, synthesis optimizes both into the exact same 4-input LUT (1 Cyclone II/IV 4-LUT + 1 expansion LUT or 1 6-LUT). Including 'default: o = d;' ensures all 2-bit combinations (including X/Z in simulation) assign o, preventing any unintended latch inference.

### Example 28: `mux4_tristate` — 4-to-1 multiplexer using 4 tri-state buffers
Tri-State MUX One-Hot Condition & FPGA Implementation: For four tri-state buffers (bufif1 b0..b3) driving a common wire o without contention (X) or floating (Z), the 4 enable signals (e0, e1, e2, e3) must be strictly ONE-HOT (exactly one enable is 1'b1 and the other three are 1'b0 for every select value s[1:0]). In mux4_tristate_gate, a 2-to-4 one-hot decoder (e0 = ~s1&~s0, e1 = ~s1&s0, e2 = s1&~s0, e3 = s1&s0) guarantees this. Modern FPGAs (including Cyclone II/IV) have no internal tri-state bus lines inside the logic fabric; Quartus automatically converts internal tri-state multiplexers into standard LUT-based AND-OR multiplexers.

### Example 29: `decoder_3to8` — 3-to-8 active-LOW decoder
3-to-8 Active-LOW (One-Cold) Decoder Truth Table: In decoder_3to8, res = ~(8'b0000_0001 << s), so exactly one output bit res[s] is 0 (active-LOW) and the other seven bits are 1. 8-row truth table (s[2:0] -> res[7:0]): 000 -> 1111_1110 (8'hFE); 001 -> 1111_1101 (8'hFD); 010 -> 1111_1011 (8'hFB); 011 -> 1111_0111 (8'hF7); 100 -> 1110_1111 (8'hEF); 101 -> 1101_1111 (8'hDF); 110 -> 1011_1111 (8'hBF); 111 -> 0111_1111 (8'h7F). Active-LOW decoder outputs are standard in TTL/CMOS ICs (such as the 74HC138) because memory/peripheral chip-select pins (/CS, /OE, /WE) are active-LOW and NAND gates are smaller and faster than AND gates in CMOS.

### Example 30: `prio_enc_if` — 8-to-3 priority encoder (if-else)
8-to-3 Priority Encoder Table (sel[0] Highest Priority): Because 'if (sel[0])' is checked first, sel[0]=1 masks all upper bits sel[7:1]. 8-row compressed priority table (sel[7:0] -> code[2:0]): XXXX_XXX1 -> 000; XXXX_XX10 -> 001; XXXX_X100 -> 010; XXXX_1000 -> 011; XXX1_0000 -> 100; XX10_0000 -> 101; X100_0000 -> 110; 1000_0000 -> 111. When sel = 8'b0000_0000 (no input active), execution falls into the final 'else' branch and outputs code = 3'b111, which is ambiguous with sel = 8'b1000_0000 unless an extra 'valid = |sel' output is added.

### Example 31: `prio_enc_dc` — 8-to-3 priority encoder (casez don't-care)
Priority Encoder with casez Don't-Cares: Both Example 30 (if-else chain) and Example 31 (casez with 'z'/'?' wildcards) implement the exact same priority function where sel[0] has highest priority. In synthesis, both produce the same priority-encoded LUT network. In simulation, 'casez' treats 'z' (or '?') in the case item literals as don't-care wildcards matching 0, 1, or z, allowing the 8-row priority table from Example 30 to be written directly as a compact 8-line table instead of deeply nested if-else statements.

### Example 32: `lshift_8bit` — 8-bit logical left barrel shifter (0..3 bits)
2-Stage Logarithmic Barrel Shifter & Trace: An 8-bit barrel shifter for sel[1:0] in {0..3} is built from two stages of eight 2-to-1 MUXes (16 mux2_cell instances total): Stage 1 controlled by sel[0] shifts by 0 or 1 bit (s1 = sel[0] ? {di[6:0], 1'b0} : di); Stage 2 controlled by sel[1] shifts s1 by 0 or 2 bits (so = sel[1] ? {s1[5:0], 2'b00} : s1). Tracing di = 8'b1010_0101 (8'hA5) with sel = 2'b10 (shift left by 2): Stage 1 (sel[0] = 0): passes di unchanged -> s1 = 8'b1010_0101 (8'hA5); Stage 2 (sel[1] = 1): shifts s1 left by 2 bits, filling s1[1:0] with 2'b00 -> so = {s1[5:0], 2'b00} = 8'b1001_0100 (8'h94).

## Chapter 6

### Example 33: `adder_u8` — 8-bit unsigned adder (no carry-in/out)
8-Bit Ripple-Carry Adder (No Carry-Out): In adder_u8_gate, eight full-adder cells (fa_cell fa0..fa7) are chained from LSB (ci = 0) to MSB. For a = 8'hF0 (240) and b = 8'h20 (32), the true 9-bit mathematical sum is 240 + 32 = 272 = 9'h110. Because sum[7:0] is only 8 bits wide and there is no carry-out port, the 9th bit (co[7] = 1) is discarded and sum[7:0] wraps modulo 256 to 8'h10 (16).

### Example 34: `adder_u8_ci` — 8-bit unsigned adder with carry-in
Carry-In Connection in Ripple-Carry Adder: In adder_u8_ci_gate, the external carry-in port ci is connected directly to the .ci(ci) input of the least-significant full-adder cell fa0 (which in Example 33 was tied to constant 1'b0). All upper stages fa1..fa7 remain chained via .ci(co[i-1]), computing sum = a + b + ci.

### Example 35: `adder_u8_co` — 8-bit unsigned adder with carry-out
9-Bit Zero-Extension for Carry-Out: In Verilog, the bit-width of an addition expression is determined by the width of the widest operand (or left-hand side in context-determined assignments). Writing '{1'b0, a} + {1'b0, b}' explicitly zero-extends both 8-bit unsigned operands to 9 bits before adding, guaranteeing a 9-bit unsigned sum whose MSB (bit 8) is the unsigned carry-out co and whose lower 8 bits [7:0] are sum.

### Example 36: `adder_u8_cico` — 8-bit unsigned adder with carry-in and carry-out
Cascading Two 8-Bit Adders into a 16-Bit Adder: Because adder_u8_cico provides both carry-in (ci) and carry-out (co), two instances can be cascaded to build a 16-bit unsigned adder (a[15:0] + b[15:0] + cin -> {cout, sum[15:0]}): Instance u_low processes the lower byte (.a(a[7:0]), .b(b[7:0]), .ci(cin), .sum(sum[7:0]), .co(c_mid)); Instance u_high processes the upper byte (.a(a[15:8]), .b(b[15:8]), .ci(c_mid), .sum(sum[15:8]), .co(cout)).

### Example 37: `adder_s8_cico` — 8-bit signed adder with carry-in and sign extension
Signed vs. Unsigned 9-Bit Extension: In Example 36 (unsigned), operands are zero-extended ('{1'b0, a} + {1'b0, b} + ci'), whereas in Example 37 (signed), operands are SIGN-EXTENDED by duplicating their sign bit ('{a[7], a} + {b[7], b} + ci'). For a = 8'h80 (-128 = 8'b1000_0000), b = 8'hFF (-1 = 8'b1111_1111), ci = 0: Sign-extended 9-bit operands are 9'b1_1000_0000 (-128) + 9'b1_1111_1111 (-1) = 9'b1_0111_1111 (-129). Thus co = 1'b1 (9th sign bit) and sum = 8'h7F (+127), where sum[7]=0 != co=1 indicates two's-complement signed negative overflow!

### Example 38: `comp_u8` — 8-bit unsigned magnitude comparator (a >= b)
Unsigned Comparator from Subtractor Carry/Borrow: In hardware, a - b is computed by adding a + (~b) + 1 using an 8-bit full-adder chain (fa0 with ci=1, fa0..fa7 with b inverted). Mathematically, a + (255 - b) + 1 = 256 + (a - b). Therefore, the carry-out of the MSB full adder (c[7]) is 1 if and only if 256 + (a - b) >= 256, i.e., a >= b! Thus cmp = c[7] implements (a >= b) directly without a separate comparator tree.

### Example 39: `mult_u8x4` — Combinational unsigned 8x4 multiplier
Combinational 8x4 Multiplier Bit-Width & Partial Products (Ex. 39 & 41): For an 8-bit unsigned operand a (max 255 = 2^8 - 1) and a 4-bit unsigned operand b (max 15 = 2^4 - 1), the maximum product is 255 * 15 = 3825 = 12'hEF1 < 4096 = 2^12, requiring exactly 8 + 4 = 12 output bits (res[11:0]). In mult_u8x4_gate, thirty-two 2-input AND gates form four 8-bit partial products pp_k[7:0] = a[7:0] & {8{b[k]}} (for k = 0..3), which are shifted by k bits and summed by three cascaded adders.

### Example 40: `mult_reg_u8x4` — Registered unsigned 8x4 multiplier
Registered Multiplier Timing Advantage (Ex. 40 & 42): Example 40 adds a 12-bit D flip-flop register stage (res <= a * b) at the output of the multiplier. It produces the exact same numerical product as Example 39, delayed by 1 rising clock edge (1-cycle latency). In FPGA designs, registering multiplier outputs allows the synthesis tool to pack the output registers directly inside the dedicated embedded DSP block (Cyclone II 9x9/18x18 multiplier block) and isolates the multiplier's combinational delay from downstream logic, significantly increasing Fmax.

### Example 41: `mult_u8x4` — Combinational unsigned 8x4 multiplier (template alias of Ex. 39)
Template alias of Example 39 (mult_u8x4): see Example 39 analysis above (max product 255 * 15 = 3825 = 12'hEF1, 32 AND gates + 3 shifted adders).

### Example 42: `mult_reg_u8x4` — Registered unsigned 8x4 multiplier (template alias of Ex. 40)
Template alias of Example 40 (mult_reg_u8x4): see Example 40 analysis above (1-cycle registered output, packs into embedded DSP output register).

### Example 43: `mult_pipe_u8x4` — 3-stage pipelined unsigned 8x4 multiplier
3-Stage Pipelined Multiplier Latency vs. Throughput: In mult_pipe_u8x4, three pipeline register banks (s1 <= a*b; s2 <= s1; res <= s2;) are placed along the datapath, so a new input pair (a, b) takes 3 rising clock edges to appear at res (latency = 3 clock cycles). However, a new multiplication starts every clock cycle (throughput = 1 result per clock cycle). Breaking the long combinational carry/adder tree into 3 short registered stages reduces the critical-path delay T_comb between flip-flops, enabling a much higher maximum clock frequency Fmax.

### Example 44: `mult_seq_u8x4` — Sequential / DSP-inferred unsigned 8x4 multiplier
FPGA Resource Comparison Across Multipliers (Ex. 39, 40, 43, 44): Ex. 39 (combinational) infers 1 embedded 9x9 multiplier block (or ~44 LUTs if DSPs are disabled) and 0 flip-flops, with the longest combinational pad-to-pad delay. Ex. 40 (1-stage registered) infers 1 embedded 9x9 DSP block using its internal output register (12 FFs), achieving higher Fmax. Ex. 43 (3-stage pipelined) uses 36 flip-flops (input/internal/output pipeline registers) + DSP/LUTs, achieving the highest Fmax (>250 MHz on Cyclone II/IV) at a 3-cycle latency. Ex. 44 (shift-and-add loop) unrolls the 4-iteration shift-and-add sum into an equivalent 1-cycle registered multiplier (~44 LUTs + 12 FFs or 1 DSP block).

### Example 45: `res_sharing` — Resource sharing: MUX + single 8-bit adder
Resource Sharing Trade-Off (MUX-Before-Adder vs. Adder-Before-MUX): Architecture 1 (unshared: 'res = oper ? (a + b) : (a + c)') builds TWO 8-bit ripple-carry adders (16 full adders = 16 LUTs) followed by an 8-bit 2-to-1 MUX (8 LUTs), totaling ~24 LUTs. Architecture 2 (shared in res_sharing_gate: 'op_b = oper ? b : c; res = a + op_b') places one 8-bit 2-to-1 MUX (8 LUTs) in front of a SINGLE 8-bit adder (8 LUTs), totaling ~16 LUTs (saving 8 full adders / 33% area!). In timing, Architecture 1 is slightly faster if oper arrives late (since a+b and a+c compute in parallel and only wait for 1 MUX delay), whereas Architecture 2 saves area when all inputs arrive together.

## Chapter 7

### Example 46: `ram_rf` — Single-port RAM 32x4 (Read-First mode)
Read-First Single-Port RAM Timing: In ram_rf_behav, both 'if (we) RAM[addr] <= di;' and 'dout <= RAM[addr];' use non-blocking assignments '<=' inside the same 'always @(posedge clk)' block. Because Verilog evaluates all right-hand sides before updating any left-hand side, 'dout <= RAM[addr]' samples the OLD value stored at RAM[addr] just before 'RAM[addr] <= di' overwrites it. Thus, on a clock edge where en = 1 and we = 1 at addr = 5 (where RAM[5] previously held 4'hA and di = 4'hC), dout outputs the old value 4'hA (Read-First).

### Example 47: `ram_wf` — Single-port RAM 32x4 (Write-First mode)
Write-First (Transparent) Single-Port RAM Timing: In ram_wf_behav, when en = 1 and we = 1, the code executes 'RAM[addr] <= di; dout <= di;' (or uses blocking assignment 'RAM[addr] = di; dout = RAM[addr];'). Consequently, the newly written data di is forwarded directly to the output register dout on the SAME rising clock edge as the write. When writing di = 4'hC to addr = 5 (which held 4'hA), dout immediately becomes 4'hC on that clock edge (Write-First / Write-Through).

### Example 48: `ram_nc` — Single-port RAM 32x4 (No-Change mode)
No-Change Single-Port RAM Timing: In ram_nc_behav, the read assignment is placed inside the 'else' branch of 'if (we)': 'if (we) RAM[addr] <= di; else dout <= RAM[addr];'. Therefore, during any write cycle (en = 1, we = 1), RAM[addr] is updated with di, but dout is not assigned and retains whatever value it held from the most recent read cycle (No-Change mode).

### Example 49: `ram_async` — Single-port RAM 32x4 (Asynchronous read)
Asynchronous Read RAM & Distributed LUTRAM Inference: In ram_async, writes are synchronous ('always @(posedge clk) if (we) RAM[addr] <= di;'), but the read is a continuous combinational assignment ('assign dout = RAM[addr];'). When addr changes without a clock edge, dout updates immediately (0-clock read latency). Because dedicated FPGA Block RAMs (Altera M4K/M9K, Xilinx BRAM) have synchronous address/output registers and CANNOT perform asynchronous reads, synthesis cannot use a Block RAM and must implement ram_async using distributed LUTs/flip-flops (LUTRAM).

### Example 50: `ram_false_sync` — Single-port RAM 32x4 (False synchronous read)
Why 'False Synchronous Read' Fails to Infer Block RAM: Although 'dout = RAM[addr]' is placed inside 'always @(posedge clk)', if a design either omits address/output registering or mixes asynchronous/blocking read paths in a way that does not match the hardware BRAM template, synthesis may still infer LUTs + flip-flops. In ram_false_sync, using blocking assignments 'if (we) RAM[addr] = di; dout = RAM[addr];' models a write-first registered-output RAM (32x4 array + 4 output FFs), which small arrays map to distributed RAM + 4 register FFs unless a registered read address is used.

### Example 51: `ram_sync_read` — Single-port RAM 32x4 (Synchronous read via read_a)
True Synchronous Read via Registered Address (read_a): In ram_sync_read, the address is registered on the rising clock edge ('read_a <= addr;') and the output is read via 'assign dout = RAM[read_a];'. Because the address feeding the memory array is driven directly by a clock-edge register (read_a), this exactly matches the internal hardware architecture of an FPGA synchronous Block RAM (Altera M4K/M9K or Xilinx RAMB16), where the read address is latched at posedge clk and data appears after the clock edge.

### Example 52: `ram_sync_en` — Single-port Block RAM 32x4 with enable
Block RAM with Global Clock Enable (en): In ram_sync_en, the entire synchronous process is gated by 'if (en)'. When en = 0, both the write operation ('if (we) RAM[addr] <= di;') and the read update ('dout <= RAM[addr];') are disabled: the memory array contents are untouched and dout holds its previous value. In FPGA hardware, the 'en' signal maps directly to the dedicated clock-enable / port-enable pin (ENA / CLKEN) of the M4K/M9K Block RAM primitive, saving dynamic power when the memory is idle.

### Example 53: `dpram_oneclk` — Dual-port RAM 32x4 (single clock, sync read)
Dual-Port RAM (One Clock) & Read-During-Write at Same Address: Port A (address a) is a read/write port ('if (we) RAM[a] <= di; spo <= RAM[a];') and Port B (address dpra) is a synchronous read-only port ('dpo <= RAM[dpra];'). When we = 1 and both ports address the same location (a == dpra), because non-blocking '<=' is used, both spo and dpo sample the OLD value of RAM[a] before RAM[a] is updated with di (Read-First behavior on both ports).

### Example 54: `dpram_2clk` — Dual-port RAM 32x4 (two independent clocks)
True Dual-Clock Dual-Port RAM & Write/Read Collision: Port A is clocked by clka (write + read doa) and Port B is clocked by clkb (read dob with enable enb), allowing transfers between two asynchronous clock domains (e.g., a FIFO buffer). If Port A writes to address X on posedge clka at the exact same instant (within the setup/hold window) that Port B reads from the same address X on posedge clkb, a read-write clock collision occurs: RAM[X] is still written with dia, but dob on Port B may capture metastable/indeterminate bits for that single cycle.

### Example 55: `dpram_async` — Dual-port RAM 32x4 (asynchronous read)
Dual-Port RAM with Asynchronous Read (spo, dpo): Both read ports use continuous assignments ('assign spo = RAM[a]; assign dpo = RAM[dpra];'), so changing either a or dpra updates spo or dpo instantaneously without a clock edge. On Xilinx FPGAs, this maps directly to the RAM32X1D distributed Dual-Port LUTRAM primitive; on Altera Cyclone II, because M4K blocks require synchronous inputs, Quartus synthesizes it from logic elements (128 flip-flops + two 32-to-1 MUX trees).

### Example 56: `dpram_false` — Dual-port RAM 32x4 (false synchronous read)
Dual-Port False Synchronous Read vs. Asynchronous Read: In Example 55, spo and dpo change asynchronously whenever a or dpra changes. In Example 56, spo and dpo are updated only on 'posedge clk' inside the clocked always block ('if (we) RAM[a] = di; spo = RAM[a]; dpo = RAM[dpra];'), adding a 4-bit output register on spo and a 4-bit output register on dpo so outputs change only on rising clock edges.

### Example 57: `dpram_sync` — Dual-port RAM 32x4 (synchronous read via read_a/read_dpra)
Dual-Port Synchronous Read via Registered Addresses (read_a, read_dpra): On each rising clock edge, two 5-bit address registers latch 'read_a <= a;' and 'read_dpra <= dpra;', and the outputs are driven by 'assign spo = RAM[read_a]; assign dpo = RAM[read_dpra];'. Registering both port addresses inside the synchronous block matches the native dual-port M4K/M9K Block RAM hardware architecture (where address registers are built into the RAM block), allowing Quartus to infer a single M4K Block RAM with zero LUT multiplexers.

### Example 58: `rom_sync` — 32x4 synchronous ROM
32x4 Synchronous ROM: The ROM has no write-enable (we) and no data-in (di) port because its 32 x 4-bit contents are fixed constants defined at compile time via the 'case (addr)' table. From the case statement in rom_sync_behav, the 4-bit stored words for the first four addresses are: addr = 0 (5'd0) -> data = 4'b0010 (4'h2); addr = 1 (5'd1) -> data = 4'b0010 (4'h2); addr = 2 (5'd2) -> data = 4'b1110 (4'hE); addr = 3 (5'd3) -> data = 4'b0100 (4'h4).

## Chapter 8

### Example 59: `fsm_1proc` — 4-state Moore FSM with single clocked process
Single-Process FSM (Registered Output Timing): In fsm_1proc_behav, both 'state <=' and 'outp <=' are assigned inside the single clocked block 'always @(posedge clk or posedge reset)'. Consequently, outp is stored in its own dedicated flip-flop (dff_ps ffo in the gate model). In fsm_1proc, because each case branch assigns the output corresponding to the NEXT state (e.g., in s1 with x1=0: 'state <= s3; outp <= 1'b0;'), the registered output outp transitions on the exact same clock edge as the state register, eliminating combinational output glitches!

### Example 60: `fsm_2proc` — 4-state Moore FSM with two processes
Two-Process Moore FSM State Diagram & Table: The 4 states are encoded as s1 = 2'b00 (outp=1), s2 = 2'b01 (outp=1), s3 = 2'b10 (outp=0), s4 = 2'b11 (outp=0). State transition & Moore output table: • State s1 (00, outp=1): if x1=1 -> next state s2 (01); if x1=0 -> next state s3 (10). • State s2 (01, outp=1): for any x1 (0 or 1) -> next state s4 (11). • State s3 (10, outp=0): for any x1 (0 or 1) -> next state s4 (11). • State s4 (11, outp=0): for any x1 (0 or 1) -> next state s1 (00). Async reset = 1 forces state -> s1 (00, outp=1).

### Example 61: `fsm_3proc` — 4-state Moore FSM with three processes
Three-Process Moore FSM Minimized Boolean Equations: Let current state be (q1, q0) = state[1:0] and next state be (d1, d0) = next_state[1:0]. From the transition table: (q1,q0)=00 (s1): x1=0 -> (d1,d0)=10; x1=1 -> (d1,d0)=01. (q1,q0)=01 (s2): x1=X -> (d1,d0)=11. (q1,q0)=10 (s3): x1=X -> (d1,d0)=11. (q1,q0)=11 (s4): x1=X -> (d1,d0)=00. Minimized next-state & output equations implemented in fsm_3proc_gate: • d1 = (~q1 & ~q0 & ~x1) | (~q1 & q0) | (q1 & ~q0) = (q1 ^ q0) | (~q1 & ~q0 & ~x1) • d0 = (~q1 & ~q0 &  x1) | (~q1 & q0) | (q1 & ~q0) = (q1 ^ q0) | (~q1 & ~q0 &  x1) • outp = (~q1 & ~q0) | (~q1 & q0) = ~q1.
