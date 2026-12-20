// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
// Testbench for OS0305 (8x8 approximate multiplier, 2-cycle latency)
//  1. Reset test
//  2. Directed corner cases
//  3. Exhaustive sweep of all 65536 input pairs (pipelined, 1 product/clock)
//  4. Error statistics vs exact a*b (design is APPROXIMATE, so errors are expected)
//  Prints "TEST PASSED" if no X/Z appears on p and the latency/reset behaviour is correct.
module OS0305_tb;
    reg         clk = 0;
    reg         rst_n = 0;
    reg  [7:0]  a = 0, b = 0;
    wire [15:0] p;

    OS0305 dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .p(p));

    always #5 clk = ~clk;                       // 100 MHz

    // ---- bookkeeping ----
    integer i, j, k;
    integer errors_x;         // X/Z count
    integer n_wrong;          // number of inexact products
    integer max_err;
    reg [63:0] sum_abs_err;
    reg [63:0] sum_rel_x1e6;
    integer exact, diff, absd;

    // expected-operand pipeline (2 stages) for checking
    reg [7:0] a_d1, b_d1, a_d2, b_d2;
    reg       valid_d1, valid_d2;
    reg       checking;

    always @(posedge clk) begin
        a_d1 <= a;   b_d1 <= b;   valid_d1 <= rst_n;
        a_d2 <= a_d1; b_d2 <= b_d1; valid_d2 <= valid_d1;
    end

    // sample p just before the next edge; at that time p corresponds to inputs applied 2 edges ago
    always @(negedge clk) begin
        if (checking && valid_d2) begin
            if (^p === 1'bx) begin
                errors_x = errors_x + 1;
                $display("X/Z on p for a=%0d b=%0d", a_d2, b_d2);
            end else begin
                exact = a_d2 * b_d2;
                diff  = $signed({1'b0,p}) - exact;
                absd  = (diff < 0) ? -diff : diff;
                if (diff != 0) n_wrong = n_wrong + 1;
                if (absd > max_err) max_err = absd;
                sum_abs_err = sum_abs_err + absd;
                if (exact != 0) sum_rel_x1e6 = sum_rel_x1e6 + (absd * 64'd1000000) / exact;
            end
        end
    end

    initial begin
        $dumpfile("OS0305_tb.vcd");
        $dumpvars(0, OS0305_tb);
        errors_x = 0; n_wrong = 0; max_err = 0; sum_abs_err = 0; sum_rel_x1e6 = 0;
        checking = 0;

        // ---------- 1. reset ----------
        a = 8'hFF; b = 8'hFF;
        repeat (3) @(posedge clk);
        #1;
        if (p !== 16'd0) begin
            $display("FAIL: p not zero during reset (p=%h)", p);
            errors_x = errors_x + 1;
        end
        @(negedge clk); rst_n = 1;

        // ---------- 2. directed cases (printed) ----------
        $display("---- directed cases (a, b, exact, approx) ----");
        directed(8'd0,   8'd0);
        directed(8'd1,   8'd1);
        directed(8'd2,   8'd3);
        directed(8'd15,  8'd15);
        directed(8'd16,  8'd16);
        directed(8'd85,  8'd170);
        directed(8'd100, 8'd200);
        directed(8'd128, 8'd128);
        directed(8'd255, 8'd0);
        directed(8'd255, 8'd1);
        directed(8'd255, 8'd255);

        // ---------- 3. exhaustive sweep ----------
        $display("---- exhaustive sweep: 65536 pairs ----");
        checking = 1;
        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1) begin
                @(negedge clk);
                a = i[7:0]; b = j[7:0];
            end
        repeat (4) @(negedge clk);   // flush pipeline
        checking = 0;

        // ---------- 4. mid-stream reset check ----------
        a = 8'd200; b = 8'd200;
        repeat (3) @(posedge clk);
        @(negedge clk); rst_n = 0;
        @(posedge clk); #1;
        if (p !== 16'd0) begin
            $display("FAIL: mid-stream reset did not clear p"); errors_x = errors_x + 1;
        end
        @(negedge clk); rst_n = 1;

        // ---------- report ----------
        $display("=======================================================");
        $display(" Total pairs checked : 65536 (approx)");
        $display(" Inexact products    : %0d  (error rate %0d.%02d %%)", n_wrong,
                 (n_wrong*100)/65536, ((n_wrong*10000)/65536)%100);
        $display(" Max abs error       : %0d", max_err);
        $display(" Mean abs error (MED): %0d.%03d", sum_abs_err/65536, ((sum_abs_err*1000)/65536)%1000);
        $display(" MRED                : %0d.%04d %%", (sum_rel_x1e6/65536)/10000,
                 (sum_rel_x1e6/65536)%10000);
        $display(" X/Z or reset errors : %0d", errors_x);
        $display("=======================================================");
        if (errors_x == 0) $display("TEST PASSED");
        else               $display("TEST FAILED");
        $finish;
    end

    // apply one directed vector, wait for 2-cycle latency, print
    task directed(input [7:0] ta, input [7:0] tb);
        begin
            @(negedge clk); a = ta; b = tb;
            repeat (2) @(negedge clk);
            @(negedge clk);
            $display("a=%3d b=%3d  exact=%5d  approx=%5d", ta, tb, {8'd0,ta}*{8'd0,tb}, p);
        end
    endtask
endmodule
