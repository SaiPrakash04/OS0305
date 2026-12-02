// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
// Registered wrapper around the combinational OS0305 core so that the
// design has a clock, a reset and a well-defined timing path.
//   cycle N   : a, b sampled into input registers
//   cycle N+1 : core output captured into the output register
//   cycle N+2 : p is valid  (latency = 2 clocks, throughput = 1 product/clock)
module OS0305_top (
    input  wire        clk,
    input  wire        rst_n,   // active-low synchronous reset
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output reg  [15:0] p
);
    reg  [7:0]  a_q, b_q;
    wire [15:0] p_core;

    OS0305 u_core (.o(p_core), .a(a_q), .b(b_q));

    always @(posedge clk) begin
        if (!rst_n) begin
            a_q <= 8'd0;
            b_q <= 8'd0;
            p   <= 16'd0;
        end else begin
            a_q <= a;
            b_q <= b;
            p   <= p_core;
        end
    end
endmodule
