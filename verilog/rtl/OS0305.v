// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
// =============================================================
// OS0305 8x8 approximate multiplier - single-file design
// Modules (bottom-up): fa, appr_comp, conv_comp, OS0305_core, OS0305
// Top module for MPW: OS0305
// =============================================================

// ----------------- from fa.v -----------------
module fa(c,s,x1,x2,x3);
input x1,x2,x3;
output c,s;
assign s=x1^x2^x3;
assign c=(x1&x2)|(x2&x3)|(x3&x1);
endmodule

// ----------------- from appr_comp.v -----------------
module appr_comp(cb,sb,x4,x3,x2,x1);
input x4,x3,x2,x1;
output cb,sb;
wire s1,s2,s3,s4;
nor m1 (s1,x1,x2);
nor m2 (s2,x3,x4);
nor m3 (cb,s1,s2);
xnor m4 (s3,x1,x2);
xnor m5 (s4,x3,x4);
or m6 (sb,s3,s4);
endmodule

// ----------------- from conv_comp.v -----------------
module conv_comp (cout,carry,sum,cin,x4,x3,x2,x1);
input cin,x4,x3,x2,x1;
output cout,carry,sum;
wire s1;
fa m1 (cout,s1,x1,x2,x3);
fa m2 (carry,sum,s1,x4,cin);
endmodule

// ----------------- from OS0305.v (renamed OS0305_core) -----------------
// 8x8 approximate multiplier (corrected version)
//  - pp[8*r+c] = a[c] & b[r]  (bit weight = r+c)
//  - Stage 1/2: Wallace-style reduction using fa, appr_comp (approximate)
//    and conv_comp (exact 4:2). Every cell now only combines bits of the
//    SAME weight (carry outputs go to weight+1).
//  - Stage 3: ripple-carry final adder.
//  - Output widened to 16 bits (255*255 = 65025 needs bit 15).
module OS0305_core (o,a,b);
input  [7:0]  a,b;
output [15:0] o;

wire [63:0] pp;          // partial products (pp[0] drives o[0])
wire [7:0]  c, s;        // fa carry/sum (stage 1: [0..3], stage 2: [5..7])
wire [5:0]  cc, cs;      // appr_comp carry/sum (stage 1: [0..3], stage 2: [4..5])
wire [11:0] co, ca, sc;  // conv_comp cout/carry/sum
wire [14:0] oc;          // final ripple adder carries
wire        x1c, x1s, x2c;

// ---------------- partial product generation ----------------
and a00(o[0],a[0],b[0]);
and a01(pp[1],a[1],b[0]);
and a02(pp[2],a[2],b[0]);
and a03(pp[3],a[3],b[0]);
and a04(pp[4],a[4],b[0]);
and a05(pp[5],a[5],b[0]);
and a06(pp[6],a[6],b[0]);
and a07(pp[7],a[7],b[0]);

and a10(pp[8],a[0],b[1]);
and a11(pp[9],a[1],b[1]);
and a12(pp[10],a[2],b[1]);
and a13(pp[11],a[3],b[1]);
and a14(pp[12],a[4],b[1]);
and a15(pp[13],a[5],b[1]);
and a16(pp[14],a[6],b[1]);
and a17(pp[15],a[7],b[1]);

and a20(pp[16],a[0],b[2]);
and a21(pp[17],a[1],b[2]);
and a22(pp[18],a[2],b[2]);
and a23(pp[19],a[3],b[2]);
and a24(pp[20],a[4],b[2]);
and a25(pp[21],a[5],b[2]);
and a26(pp[22],a[6],b[2]);
and a27(pp[23],a[7],b[2]);

and a30(pp[24],a[0],b[3]);
and a31(pp[25],a[1],b[3]);
and a32(pp[26],a[2],b[3]);
and a33(pp[27],a[3],b[3]);
and a34(pp[28],a[4],b[3]);
and a35(pp[29],a[5],b[3]);
and a36(pp[30],a[6],b[3]);
and a37(pp[31],a[7],b[3]);

and a40(pp[32],a[0],b[4]);
and a41(pp[33],a[1],b[4]);
and a42(pp[34],a[2],b[4]);
and a43(pp[35],a[3],b[4]);
and a44(pp[36],a[4],b[4]);
and a45(pp[37],a[5],b[4]);
and a46(pp[38],a[6],b[4]);
and a47(pp[39],a[7],b[4]);

and a50(pp[40],a[0],b[5]);
and a51(pp[41],a[1],b[5]);
and a52(pp[42],a[2],b[5]);
and a53(pp[43],a[3],b[5]);
and a54(pp[44],a[4],b[5]);
and a55(pp[45],a[5],b[5]);
and a56(pp[46],a[6],b[5]);
and a57(pp[47],a[7],b[5]);

and a60(pp[48],a[0],b[6]);
and a61(pp[49],a[1],b[6]);
and a62(pp[50],a[2],b[6]);
and a63(pp[51],a[3],b[6]);
and a64(pp[52],a[4],b[6]);
and a65(pp[53],a[5],b[6]);
and a66(pp[54],a[6],b[6]);
and a67(pp[55],a[7],b[6]);

and a70(pp[56],a[0],b[7]);
and a71(pp[57],a[1],b[7]);
and a72(pp[58],a[2],b[7]);
and a73(pp[59],a[3],b[7]);
and a74(pp[60],a[4],b[7]);
and a75(pp[61],a[5],b[7]);
and a76(pp[62],a[6],b[7]);
and a77(pp[63],a[7],b[7]);

// ---------------- stage 1 ----------------
fa        f1  (c[0],s[0],pp[2],pp[9],pp[16]);                 // fixed: pp[9] (was pp[11])
appr_comp f2  (cc[0],cs[0],pp[3],pp[10],pp[17],pp[24]);
appr_comp f3  (cc[1],cs[1],pp[4],pp[11],pp[18],pp[25]);
appr_comp f4  (cc[2],cs[2],pp[5],pp[12],pp[19],pp[26]);
appr_comp f5  (cc[3],cs[3],pp[6],pp[13],pp[20],pp[27]);
fa        f6  (c[1],s[1],pp[34],pp[41],pp[48]);
conv_comp f7  (co[0],ca[0],sc[0],1'b0 ,pp[7],pp[14],pp[21],pp[28]);
conv_comp f8  (co[1],ca[1],sc[1],1'b0 ,pp[35],pp[42],pp[49],pp[56]);
conv_comp f9  (co[2],ca[2],sc[2],co[0],pp[15],pp[22],pp[29],pp[36]);
conv_comp f10 (co[3],ca[3],sc[3],1'b0 ,co[1],pp[43],pp[50],pp[57]);
conv_comp f11 (co[4],ca[4],sc[4],co[2],pp[23],pp[30],pp[37],pp[44]);
fa        f12 (c[2],s[2],co[3],pp[51],pp[58]);
conv_comp f13 (co[5],ca[5],sc[5],co[4],pp[31],pp[38],pp[45],pp[52]);
conv_comp f14 (co[6],ca[6],sc[6],co[5],pp[39],pp[46],pp[53],pp[60]);
conv_comp f15 (co[7],ca[7],sc[7],1'b0 ,co[6],pp[47],pp[54],pp[61]);
fa        f16 (c[3],s[3],co[7],pp[55],pp[62]);

// ---------------- stage 2 (same-weight grouping) ----------------
// weight 4 : cc0, cs1, pp32
fa        s1  (c[4],s[4],cc[0],cs[1],pp[32]);
// weight 5 : cc1, cs2, pp33, pp40   (fixed: pp[40], was pp[50])
appr_comp s2  (cc[4],cs[4],cc[1],cs[2],pp[33],pp[40]);
// weight 6 : cc2, cs3, s1, cc4
appr_comp s3  (cc[5],cs[5],cc[2],cs[3],s[1],cc[4]);
// weight 7 : cc3, c1, sc0, sc1, (cin = cc5)
conv_comp s4  (co[8], ca[8], sc[8], cc[5],cc[3],c[1],sc[0],sc[1]);
// weight 8 : ca0, ca1, sc2, sc3, (cin = co8)   (fixed: uses ca3/sc3, no reuse of ca1/sc1)
conv_comp s5  (co[9], ca[9], sc[9], co[8],ca[0],ca[1],sc[2],sc[3]);
// weight 9 : ca2, ca3, sc4, s2, (cin = co9)
conv_comp s6  (co[10],ca[10],sc[10],co[9],ca[2],ca[3],sc[4],s[2]);
// weight 10: ca4, c2, sc5, pp59, (cin = co10)
conv_comp s7  (co[11],ca[11],sc[11],co[10],ca[4],c[2],sc[5],pp[59]);
// weight 11: co11, ca5, sc6
fa        s8  (c[5],s[5],co[11],ca[5],sc[6]);
// weight 12: c5, ca6, sc7
fa        s9  (c[6],s[6],c[5],ca[6],sc[7]);
// weight 13: c6, ca7, s3
fa        s10 (c[7],s[7],c[6],ca[7],s[3]);

// ---------------- stage 3: ripple-carry final adder ----------------
fa t1  (oc[1], o[1], 1'b0 ,pp[1],pp[8]);        // w1
fa t2  (oc[2], o[2], oc[1],s[0], 1'b0);         // w2
fa t3  (oc[3], o[3], oc[2],c[0], cs[0]);        // w3
fa t4  (oc[4], o[4], oc[3],s[4], 1'b0);         // w4   (fixed: o[3]/o[2] numbering)
fa t5  (oc[5], o[5], oc[4],c[4], cs[4]);        // w5
fa t6  (oc[6], o[6], oc[5],cs[5],1'b0);         // w6
fa t7  (oc[7], o[7], oc[6],sc[8],1'b0);         // w7
fa t8  (oc[8], o[8], oc[7],sc[9],ca[8]);        // w8
fa t9  (oc[9], o[9], oc[8],sc[10],ca[9]);       // w9
fa t10 (oc[10],o[10],oc[9],sc[11],ca[10]);      // w10
fa t11 (oc[11],o[11],oc[10],s[5],ca[11]);       // w11
fa t12 (oc[12],o[12],oc[11],s[6],1'b0);         // w12
fa t13 (oc[13],o[13],oc[12],s[7],1'b0);         // w13
fa t14a(x1c,x1s,c[3],pp[63],c[7]);              // w14
fa t14b(x2c,o[14],x1s,oc[13],1'b0);             // w14
or t15 (o[15],x1c,x2c);                         // w15
endmodule

// ----------------- from OS0305_top.v (renamed OS0305, TOP) -----------------
// Registered wrapper around the combinational OS0305 core so that the
// design has a clock, a reset and a well-defined timing path.
//   cycle N   : a, b sampled into input registers
//   cycle N+1 : core output captured into the output register
//   cycle N+2 : p is valid  (latency = 2 clocks, throughput = 1 product/clock)
module OS0305 (
    input  wire        clk,
    input  wire        rst_n,   // active-low synchronous reset
    input  wire [7:0]  a,
    input  wire [7:0]  b,
    output reg  [15:0] p
);
    reg  [7:0]  a_q, b_q;
    wire [15:0] p_core;

    OS0305_core u_core (.o(p_core), .a(a_q), .b(b_q));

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
