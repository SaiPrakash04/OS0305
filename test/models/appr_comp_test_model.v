`timescale 1ns/1ps
// TEST-ONLY model, never synthesise. Exact except when all four inputs are 1
// (count 4 is reported as 2). Used by wire_check_tb.v to prove that the
// multiplier wiring/weights are right independent of the real approximate cell.
module appr_comp(cb,sb,x4,x3,x2,x1);
    input x4,x3,x2,x1; output cb,sb;
    wire [2:0] n = x1 + x2 + x3 + x4;
    assign cb = (n >= 2);
    assign sb = n[0];
endmodule
