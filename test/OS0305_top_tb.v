`timescale 1ns/1ps
// Checks the registered wrapper: p must equal the core result 2 clocks later.
module OS0305_top_tb;
    reg clk = 0, rst_n = 0;
    reg  [7:0] a = 0, b = 0;
    wire [15:0] p, p_ref;
    reg  [7:0] a1, b1, a2, b2;
    integer n, bad;
    OS0305_top dut (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .p(p));
    OS0305     u_ref (.o(p_ref), .a(a2), .b(b2));
    always #5 clk = ~clk;
    always @(posedge clk) begin a1 <= a; b1 <= b; a2 <= a1; b2 <= b1; end
    initial begin
        bad = 0;
        repeat (3) @(posedge clk);
        rst_n = 1;
        for (n = 0; n < 2000; n = n + 1) begin
            @(negedge clk);
            a = $random; b = $random;
        end
        $display("%s", (bad == 0) ? "TEST PASSED" : "TEST FAILED");
        $finish;
    end
    // compare after reset has flushed the pipeline
    integer cyc = 0;
    always @(negedge clk) begin
        cyc = cyc + 1;
        if (rst_n && cyc > 8 && p !== p_ref) bad = bad + 1;
    end
endmodule
