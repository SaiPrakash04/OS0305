#!/usr/bin/env bash
# Gate-level (pre-layout) simulation of the synthesised OS0305 netlist with the PDK cell models.
# Run scripts/run_synth.sh first. Results should match the RTL run exactly (same ER/MED/MRED).
set -euo pipefail
cd "$(dirname "$0")/.."
PDK_DIR="${PDK_DIR:-$HOME/my_dtech/Open_Source_SCL_1.2micron_PDK_digital/open_source_scl_c1d/open_pdks/sclc1d}"
MODELS="${MODELS:-$PDK_DIR/digital_c1d/verilog/c1d.v}"
OUT="${OUT:-build}"
iverilog -g2005 -o "$OUT/gl_sim" test/OS0305_tb.v "$OUT/OS0305_sys.v" "$MODELS"
(cd "$OUT" && vvp gl_sim | tee gl_sim.log)
