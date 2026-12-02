# Timing constraints for OS0305_top  -- PLACEHOLDER VALUES, tune after first STA run.
# Clock: 50 MHz to start with; tighten once slack is known.
create_clock -name clk -period 20.0 [get_ports clk]
set_clock_uncertainty 0.25 [get_clocks clk]

# External I/O assumed to be launched/captured by a 20 % margin of the clock.
set_input_delay  -clock clk 4.0 [get_ports {a[*] b[*] rst_n}]
set_output_delay -clock clk 4.0 [get_ports {p[*]}]

# Reasonable defaults for the pad/load model; replace with the shuttle's values.
set_load 0.05 [get_ports {p[*]}]
