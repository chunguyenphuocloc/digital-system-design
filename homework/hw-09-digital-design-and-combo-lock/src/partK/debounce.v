`timescale 1ns/1ps
// Part K: Two-FF synchronizer + debouncer + rising-edge one-shot pulse generator
module debounce_pulse #(parameter N = 19) (
    input      clk, reset, btn_in,
    output reg pulse
);
    reg s1, s2, q, q_prev;
    reg [N-1:0] cnt;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            s1 <= 1'b0; s2 <= 1'b0; q <= 1'b0; q_prev <= 1'b0;
            cnt <= {N{1'b0}}; pulse <= 1'b0;
        end else begin
            s1 <= btn_in;
            s2 <= s1;
            if (s2 == q) begin
                cnt <= {N{1'b0}};
            end else begin
                cnt <= cnt + {{(N-1){1'b0}}, 1'b1};
                if (&cnt) q <= s2;
            end
            q_prev <= q;
            pulse  <= q & (~q_prev);
        end
    end
endmodule
