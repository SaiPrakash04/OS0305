// SPDX-License-Identifier: Apache-2.0
`timescale 1ns/1ps
module fa(c,s,x1,x2,x3);
input x1,x2,x3;
output c,s;
assign s=x1^x2^x3;
assign c=(x1&x2)|(x2&x3)|(x3&x1);
endmodule
