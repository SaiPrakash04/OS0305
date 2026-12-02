`timescale 1ns/1ps
// Wiring/weight check. Compile with models/appr_comp_test_model.v INSTEAD of
// src/appr_comp.v. Expected output = a*b minus 2*2^w for every appr_comp whose
// four inputs are all 1 (w = weight of its sum output).
module wire_check_tb;
    reg [7:0] a, b; wire [15:0] o;
    OS0305 dut (.o(o), .a(a), .b(b));
    integer i, j, bad, ex;
    function ones; input x4,x3,x2,x1; ones = x1 & x2 & x3 & x4; endfunction
    initial begin
        bad = 0;
        for (i = 0; i < 256; i = i + 1) for (j = 0; j < 256; j = j + 1) begin
            a = i; b = j; #1;
            ex = i * j;
            if (ones(dut.f2.x4,dut.f2.x3,dut.f2.x2,dut.f2.x1)) ex = ex - 2*(1<<3);
            if (ones(dut.f3.x4,dut.f3.x3,dut.f3.x2,dut.f3.x1)) ex = ex - 2*(1<<4);
            if (ones(dut.f4.x4,dut.f4.x3,dut.f4.x2,dut.f4.x1)) ex = ex - 2*(1<<5);
            if (ones(dut.f5.x4,dut.f5.x3,dut.f5.x2,dut.f5.x1)) ex = ex - 2*(1<<6);
            if (ones(dut.s2.x4,dut.s2.x3,dut.s2.x2,dut.s2.x1)) ex = ex - 2*(1<<5);
            if (ones(dut.s3.x4,dut.s3.x3,dut.s3.x2,dut.s3.x1)) ex = ex - 2*(1<<6);
            if (o !== ex[15:0]) begin
                bad = bad + 1;
                if (bad < 10) $display("MISMATCH a=%0d b=%0d o=%0d exp=%0d", i, j, o, ex);
            end
        end
        $display("wiring check: %0d mismatches out of 65536", bad);
        $display("%s", (bad == 0) ? "TEST PASSED" : "TEST FAILED");
        $finish;
    end
endmodule
