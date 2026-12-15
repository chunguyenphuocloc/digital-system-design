`timescale 1ns/1ps
// Problem F4: Traffic-light controller where street A stays green for >= 3 cycles even if TA=0
// Encoding: 2'b00 = GREEN, 2'b01 = YELLOW, 2'b10 = RED
module traffic_fsm (
    input            clk, reset, ta, tb,
    output reg [1:0] la, lb
);
    localparam [2:0] S0_AG1 = 3'd0, // A green cycle 1 (forced)
                     S1_AG2 = 3'd1, // A green cycle 2 (forced)
                     S2_AG3 = 3'd2, // A green cycle 3+ (leave when ~ta)
                     S3_AY  = 3'd3, // A yellow
                     S4_BG  = 3'd4, // B green (leave when ~tb)
                     S5_BY  = 3'd5; // B yellow

    localparam [1:0] GREEN = 2'b00, YELLOW = 2'b01, RED = 2'b10;

    reg [2:0] state, nextstate;

    always @(posedge clk or posedge reset)
        if (reset) state <= S0_AG1;
        else       state <= nextstate;

    always @(*) begin
        case (state)
            S0_AG1:  nextstate = S1_AG2;
            S1_AG2:  nextstate = S2_AG3;
            S2_AG3:  nextstate = ta ? S2_AG3 : S3_AY;
            S3_AY:   nextstate = S4_BG;
            S4_BG:   nextstate = tb ? S4_BG  : S5_BY;
            S5_BY:   nextstate = S0_AG1;
            default: nextstate = S0_AG1;
        endcase
    end

    always @(*) begin
        case (state)
            S0_AG1, S1_AG2, S2_AG3: begin la = GREEN;  lb = RED;    end
            S3_AY:                  begin la = YELLOW; lb = RED;    end
            S4_BG:                  begin la = RED;    lb = GREEN;  end
            S5_BY:                  begin la = RED;    lb = YELLOW; end
            default:                begin la = GREEN;  lb = RED;    end
        endcase
    end
endmodule
