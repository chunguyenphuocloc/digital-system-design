`timescale 1ns/1ps
module tb_traffic_fsm;
    reg        clk, reset, ta, tb;
    wire [1:0] la, lb;
    integer cyc, a_green_run, errors;

    localparam [1:0] GREEN = 2'b00, YELLOW = 2'b01, RED = 2'b10;

    traffic_fsm dut (.clk(clk), .reset(reset), .ta(ta), .tb(tb), .la(la), .lb(lb));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("tb_traffic_fsm.vcd");
        $dumpvars(0, tb_traffic_fsm);
        clk = 0; reset = 1; ta = 0; tb = 0; a_green_run = 0; errors = 0;
        #12 reset = 0;

        // TA = 0 all the time! Check that street A stays green for 3 cycles each round.
        for (cyc = 0; cyc < 14; cyc = cyc + 1) begin
            #1;
            $display("cyc=%2d state=%0d ta=%b tb=%b -> LA=%b LB=%b", cyc, dut.state, ta, tb, la, lb);
            if (la == GREEN) a_green_run = a_green_run + 1;
            else begin
                if (a_green_run > 0 && a_green_run < 3) begin
                    $display("FAIL: LA stayed green only %0d cycles!", a_green_run);
                    errors = errors + 1;
                end
                a_green_run = 0;
            end
            if (la == GREEN && lb == GREEN) errors = errors + 1; // safety check
            @(posedge clk);
        end
        if (errors == 0) $display("PASS tb_traffic_fsm (TA=0 always -> LA green >= 3 cycles verified)");
        else             $display("FAIL tb_traffic_fsm (%0d errors)", errors);
        $finish;
    end
endmodule
