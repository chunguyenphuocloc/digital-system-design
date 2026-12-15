`timescale 1ns/1ps
// Problem F2: Moore and Mealy 1010 overlap detectors in clean 3-block style
module seq1010_moore (
    input  clk, reset, x,
    output reg y
);
    localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
    reg [2:0] state, nextstate;

    // 1. State register
    always @(posedge clk or posedge reset)
        if (reset) state <= S0;
        else       state <= nextstate;

    // 2. Next-state logic
    always @(*) begin
        case (state)
            S0: nextstate = x ? S1 : S0;
            S1: nextstate = x ? S1 : S2;
            S2: nextstate = x ? S3 : S0;
            S3: nextstate = x ? S1 : S4;
            S4: nextstate = x ? S3 : S0; // overlap: "10" suffix on x=1 -> S3 ("101")
            default: nextstate = S0;
        endcase
    end

    // 3. Output logic (Moore: depends only on state)
    always @(*) y = (state == S4);
endmodule

module seq1010_mealy (
    input  clk, reset, x,
    output reg y
);
    localparam [1:0] S0 = 2'd0, S1 = 2'd1, S2 = 2'd2, S3 = 2'd3;
    reg [1:0] state, nextstate;

    // 1. State register
    always @(posedge clk or posedge reset)
        if (reset) state <= S0;
        else       state <= nextstate;

    // 2. Next-state logic
    always @(*) begin
        case (state)
            S0: nextstate = x ? S1 : S0;
            S1: nextstate = x ? S1 : S2;
            S2: nextstate = x ? S3 : S0;
            S3: nextstate = x ? S1 : S2; // overlap: "101"+0 -> S2 ("10")
            default: nextstate = S0;
        endcase
    end

    // 3. Output logic (Mealy: depends on state and input x)
    always @(*) y = (state == S3) & (~x);
endmodule
