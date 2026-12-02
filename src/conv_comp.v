// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
module conv_comp (cout,carry,sum,cin,x4,x3,x2,x1);
input cin,x4,x3,x2,x1;
output cout,carry,sum;
wire s1;
fa m1 (cout,s1,x1,x2,x3);
fa m2 (carry,sum,s1,x4,cin);
endmodule
