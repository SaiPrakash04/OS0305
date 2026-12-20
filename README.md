# OS0305 - 8x8 approximate multiplier
Top module: OS0305 (clk, rst_n, a[7:0], b[7:0], p[15:0]), latency 2 clocks.
RTL: verilog/rtl/OS0305.v
Testbench: verilog/dv/OS0305_tb.v
Simulate: iverilog -g2005 -s OS0305_tb -o sim verilog/rtl/OS0305.v verilog/dv/OS0305_tb.v ; vvp sim
License: Apache-2.0
