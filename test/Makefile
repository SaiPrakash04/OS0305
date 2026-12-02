# Usage (from this directory):
#   make test     exhaustive approximate-multiplier check + error metrics
#   make wiring   proves the adder-tree wiring with an exact-except-1111 model
#   make top      checks the registered wrapper
#   make lint     Verilator lint of src/
#   make single   regenerate release/OS0305_all.v and check it compiles, lints and passes the wrapper test
#   make all      lint + wiring + top + single + test
IVERILOG ?= iverilog
VVP      ?= vvp
SRC       = ../src/OS0305.v ../src/fa.v ../src/conv_comp.v
CELL      = ../src/appr_comp.v

.PHONY: all test wiring top single lint clean
all: lint wiring top single test

test:
	$(IVERILOG) -g2005 -o sim_test OS0305_tb.v $(SRC) $(CELL)
	$(VVP) sim_test | tee test.log
	@grep -q "TEST PASSED" test.log

wiring:
	$(IVERILOG) -g2005 -o sim_wiring wire_check_tb.v $(SRC) models/appr_comp_test_model.v
	$(VVP) sim_wiring | tee wiring.log
	@grep -q "TEST PASSED" wiring.log

top:
	$(IVERILOG) -g2005 -o sim_top OS0305_top_tb.v ../src/OS0305_top.v $(SRC) $(CELL)
	$(VVP) sim_top | tee top.log
	@grep -q "TEST PASSED" top.log

single:
	python3 ../scripts/make_single.py
	$(IVERILOG) -g2005 -o sim_single OS0305_top_tb.v ../release/OS0305_all.v -s OS0305_top_tb
	$(VVP) sim_single | tee single.log
	@grep -q "TEST PASSED" single.log
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-VARHIDDEN -Wno-UNOPTFLAT --top-module OS0305_top ../release/OS0305_all.v

lint:
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Wno-VARHIDDEN -Wno-UNOPTFLAT --top-module OS0305_top ../src/OS0305_top.v $(SRC) $(CELL)

clean:
	rm -f sim_* *.log results.csv *.vcd
