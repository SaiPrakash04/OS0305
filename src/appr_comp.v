// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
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
