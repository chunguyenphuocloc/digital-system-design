`timescale 1ns/1ps
// Problem J3: 6-bit GCD unit by repeated subtraction (with start & done)
module gcd6 (
    input            clk, reset, start,
    input      [5:0] a_in, b_in,
    output reg [5:0] gcd_out,
    output reg       done
);
    localparam [1:0] IDLE = 2'd0, CALC = 2'd1, FINISH = 2'd2;
    reg [1:0] state, nextstate;
    reg [5:0] a, b;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state   <= IDLE;
            a       <= 6'd0;
            b       <= 6'd0;
            gcd_out <= 6'd0;
        end else begin
            state <= nextstate;
            case (state)
                IDLE: if (start) begin
                    a <= a_in;
                    b <= b_in;
                end
                CALC: begin
                    if (a > b)      a <= a - b;
                    else if (b > a) b <= b - a;
                    else            gcd_out <= a;
                end
                default: ;
            endcase
        end
    end

    always @(*) begin
        done = 1'b0;
        case (state)
            IDLE:   nextstate = start ? CALC : IDLE;
            CALC:   nextstate = (a == b) ? FINISH : CALC;
            FINISH: begin done = 1'b1; nextstate = start ? FINISH : IDLE; end
            default: nextstate = IDLE;
        endcase
    end
endmodule
