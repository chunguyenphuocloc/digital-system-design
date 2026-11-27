// lab3_top.v - DE2-115 Top-level integration for Lab 3
`timescale 1ns/1ps

module lab3_top (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,      // KEY[0]: Reset_n, KEY[1]: Step clock, KEY[2]: Clock mode
    input  wire [17:0] SW,       // SW[17:16]: Mode select, SW[15:0]: inputs
    output wire [17:0] LEDR,
    output wire [8:0]  LEDG,
    output wire [6:0]  HEX0,
    output wire [6:0]  HEX1,
    output wire [6:0]  HEX2,
    output wire [6:0]  HEX3,
    output wire [6:0]  HEX4,
    output wire [6:0]  HEX5,
    output wire [6:0]  HEX6,
    output wire [6:0]  HEX7
);

    // ------------------------------------------------------------------------
    // Clock divider: 50 MHz to ~1.5 Hz for visible sequential operations
    // ------------------------------------------------------------------------
    reg [25:0] clk_div;
    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0])
            clk_div <= 26'd0;
        else
            clk_div <= clk_div + 1'b1;
    end
    wire auto_clk = clk_div[24]; // ~1.5 Hz clock
    
    // Clock selector: KEY[2] = 1 -> auto 1.5Hz clock, KEY[2] = 0 -> manual KEY[1] clock
    // Note: KEY is active low, invert KEY[1] for positive edge trigger on press
    wire manual_clk = ~KEY[1];
    wire sys_clk = KEY[2] ? auto_clk : manual_clk;
    wire rst_n   = KEY[0];

    // ------------------------------------------------------------------------
    // Submodule 1: C9 - BCD to 7-Segment Decoder
    // ------------------------------------------------------------------------
    wire [6:0] hex_c9;
    seg7_gl u_c9 (
        .bcd(SW[3:0]),
        .hex(hex_c9)
    );

    // ------------------------------------------------------------------------
    // Submodule 2: C12 - 4-bit ALU
    // ------------------------------------------------------------------------
    wire [3:0] alu_y;
    wire alu_cout, alu_v, alu_zero;
    alu4_gl u_alu (
        .a(SW[7:4]),
        .b(SW[3:0]),
        .op(SW[9:8]),
        .y(alu_y),
        .cout(alu_cout),
        .v(alu_v),
        .zero(alu_zero)
    );
    wire [6:0] hex_alu_y, hex_alu_a, hex_alu_b;
    seg7_gl dec_alu_y (.bcd(alu_y),   .hex(hex_alu_y));
    seg7_gl dec_alu_a (.bcd(SW[7:4]), .hex(hex_alu_a));
    seg7_gl dec_alu_b (.bcd(SW[3:0]), .hex(hex_alu_b));

    // ------------------------------------------------------------------------
    // Submodule 3: G2 - Capstone 4-bit Accumulator Datapath
    // ------------------------------------------------------------------------
    wire [3:0] acc_out;
    wire acc_cout, acc_v, acc_zero;
    acc4_gl u_acc (
        .din(SW[3:0]),
        .op(SW[5:4]),
        .en(SW[6]),
        .clk(sys_clk),
        .clrn(rst_n),
        .acc(acc_out),
        .cout(acc_cout),
        .v(acc_v),
        .zero(acc_zero)
    );
    wire [6:0] hex_acc_val, hex_acc_din;
    seg7_gl dec_acc_val (.bcd(acc_out), .hex(hex_acc_val));
    seg7_gl dec_acc_din (.bcd(SW[3:0]), .hex(hex_acc_din));

    // ------------------------------------------------------------------------
    // Submodule 4: E7 - BCD Counter
    // ------------------------------------------------------------------------
    wire [3:0] bcd_cnt_q;
    wire bcd_carry;
    bcd_cnt_gl u_bcd (
        .clk(sys_clk),
        .clrn(rst_n),
        .q(bcd_cnt_q),
        .carry(bcd_carry)
    );
    wire [6:0] hex_bcd;
    seg7_gl dec_bcd (.bcd(bcd_cnt_q), .hex(hex_bcd));

    // ------------------------------------------------------------------------
    // Output multiplexing based on SW[17:16] Mode Select
    // ------------------------------------------------------------------------
    // 00: Mode 0 - G2 Capstone Accumulator Datapath
    // 01: Mode 1 - C12 4-bit ALU
    // 10: Mode 2 - E7 BCD Counter
    // 11: Mode 3 - C9 BCD to 7-segment Decoder
    reg [17:0] ledr_reg;
    reg [8:0]  ledg_reg;
    reg [6:0]  hex0_reg, hex1_reg, hex2_reg, hex3_reg, hex4_reg, hex5_reg, hex6_reg, hex7_reg;

    always @(*) begin
        // Default blank for unassigned displays (active-low 7-seg -> 7'b1111111)
        hex1_reg = 7'b1111111;
        hex3_reg = 7'b1111111;
        hex5_reg = 7'b1111111;
        hex6_reg = 7'b1111111;
        hex7_reg = 7'b1111111;

        case (SW[17:16])
            2'b00: begin // G2 Accumulator Datapath
                ledr_reg = {11'd0, SW[6], SW[5:4], acc_out};
                ledg_reg = {5'd0, sys_clk, acc_zero, acc_v, acc_cout};
                hex0_reg = hex_acc_val; // Acc result
                hex2_reg = hex_acc_din; // din
                hex4_reg = (SW[5:4] == 2'b00) ? 7'b0001000 : // A (AND)
                           (SW[5:4] == 2'b01) ? 7'b1000000 : // O (OR)
                           (SW[5:4] == 2'b10) ? 7'b0000011 : // b (ADD)
                                               7'b0010010 ; // S (SUB)
            end

            2'b01: begin // C12 ALU
                ledr_reg = {8'd0, SW[9:8], alu_y, SW[3:0]};
                ledg_reg = {6'd0, alu_zero, alu_v, alu_cout};
                hex0_reg = hex_alu_y; // ALU result Y
                hex2_reg = hex_alu_b; // Operand B
                hex4_reg = hex_alu_a; // Operand A
            end

            2'b10: begin // E7 BCD Counter
                ledr_reg = {14'd0, bcd_cnt_q};
                ledg_reg = {7'd0, bcd_carry, sys_clk};
                hex0_reg = hex_bcd;
                hex2_reg = 7'b1111111;
                hex4_reg = 7'b1111111;
            end

            2'b11: begin // C9 7-seg decoder
                ledr_reg = {14'd0, SW[3:0]};
                ledg_reg = 9'd0;
                hex0_reg = hex_c9;
                hex2_reg = 7'b1111111;
                hex4_reg = 7'b1111111;
            end
        endcase
    end

    assign LEDR = ledr_reg;
    assign LEDG = ledg_reg;
    assign HEX0 = hex0_reg;
    assign HEX1 = hex1_reg;
    assign HEX2 = hex2_reg;
    assign HEX3 = hex3_reg;
    assign HEX4 = hex4_reg;
    assign HEX5 = hex5_reg;
    assign HEX6 = hex6_reg;
    assign HEX7 = hex7_reg;

endmodule
