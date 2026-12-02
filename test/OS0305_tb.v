`timescale 1ns/1ps
// Exhaustive self-checking testbench for OS0305 (8x8 approximate multiplier).
// Prints ER/MED/NMED/MRED/MSE, writes erroneous vectors to results.csv and
// prints "TEST PASSED" or "TEST FAILED" (the Makefile greps for this).
//
// Pass criteria (override with  -P OS0305_tb.MRED_LIMIT=... or edit below):
//   1. no X/Z on the output
//   2. a==0 or b==0 gives product 0
//   3. MRED <= MRED_LIMIT
module OS0305_tb;
    parameter real MRED_LIMIT = 0.05;

    reg  [7:0]  a, b;
    wire [15:0] o;
    OS0305 dut (.o(o), .a(a), .b(b));

    integer i, j, fd;
    integer exact, err, abs_err, max_err;
    integer err_count, x_count, zero_fail, nonzero_cnt;
    real sum_abs, sum_rel, sum_sq;
    real er, med, nmed, mred, mse;

    task check_vec;
        begin
            exact = a * b;
            if ((^o) === 1'bx) begin
                x_count = x_count + 1;
                $fwrite(fd, "%0d,%0d,%0d,X,X\n", a, b, exact);
            end else begin
                err     = $signed({1'b0,o}) - exact;
                abs_err = (err < 0) ? -err : err;
                if (err != 0) begin
                    err_count = err_count + 1;
                    $fwrite(fd, "%0d,%0d,%0d,%0d,%0d\n", a, b, exact, o, err);
                end
                if ((a == 0 || b == 0) && o != 0) zero_fail = zero_fail + 1;
                if (abs_err > max_err) max_err = abs_err;
                sum_abs = sum_abs + abs_err;
                sum_sq  = sum_sq + (abs_err * 1.0) * abs_err;
                if (exact != 0) begin
                    sum_rel = sum_rel + (abs_err * 1.0) / exact;
                    nonzero_cnt = nonzero_cnt + 1;
                end
            end
        end
    endtask

    initial begin
        err_count = 0; x_count = 0; zero_fail = 0; max_err = 0; nonzero_cnt = 0;
        sum_abs = 0.0; sum_rel = 0.0; sum_sq = 0.0;
        fd = $fopen("results.csv", "w");
        $fwrite(fd, "a,b,exact,approx,error\n");

        for (i = 0; i < 256; i = i + 1)
            for (j = 0; j < 256; j = j + 1) begin
                a = i[7:0]; b = j[7:0];
                #10 check_vec;
            end
        $fclose(fd);

        er   = err_count * 100.0 / 65536.0;
        med  = sum_abs / 65536.0;
        nmed = med / (255.0 * 255.0);
        mse  = sum_sq / 65536.0;
        mred = (nonzero_cnt > 0) ? sum_rel / nonzero_cnt : 0.0;

        $display("=========== OS0305 RESULTS ===========");
        $display("Vectors tested     : 65536");
        $display("X/Z outputs        : %0d", x_count);
        $display("Zero-operand fails : %0d", zero_fail);
        $display("Erroneous outputs  : %0d", err_count);
        $display("Error Rate (ER)    : %f %%", er);
        $display("Max |error|        : %0d", max_err);
        $display("MED                : %f", med);
        $display("NMED               : %e", nmed);
        $display("MRED               : %e", mred);
        $display("MSE                : %f", mse);
        $display("======================================");

        if (x_count != 0)        $display("CHECK FAILED: X/Z on output");
        if (zero_fail != 0)      $display("CHECK FAILED: a==0 or b==0 does not give 0");
        if (mred > MRED_LIMIT)   $display("CHECK FAILED: MRED above limit");

        if (x_count == 0 && zero_fail == 0 && mred <= MRED_LIMIT)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
