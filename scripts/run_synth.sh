#!/usr/bin/env bash
# Synthesise the design to SCL C1D cells with Yosys (no OpenLane needed).
# Usage: bash scripts/run_synth.sh [TOP]          TOP = OS0305 (default) or OS0305_top
# Optional env: PDK_DIR (path ending in .../open_pdks/sclc1d), RTL, OUT
set -euo pipefail
cd "$(dirname "$0")/.."
TOP="${1:-OS0305}"
PDK_DIR="${PDK_DIR:-$HOME/my_dtech/Open_Source_SCL_1.2micron_PDK_digital/open_source_scl_c1d/open_pdks/sclc1d}"
LIB="${LIB:-$PDK_DIR/digital_c1d/lib/c1d_core_typ.lib}"
RTL="${RTL:-release/OS0305_all.v}"
OUT="${OUT:-build}"
[ -f "$LIB" ] || { echo "Liberty file not found: $LIB (set PDK_DIR or LIB)"; exit 1; }
mkdir -p "$OUT"
sed -e "s|@LIB@|$LIB|g" -e "s|@RTL@|$RTL|g" -e "s|@TOP@|$TOP|g" -e "s|@OUT@|$OUT|g" \
    flow/synth_c1d.ys.in > "$OUT/synth_$TOP.ys"
yosys -s "$OUT/synth_$TOP.ys" -l "$OUT/yosys_$TOP.log" > /dev/null
echo "Netlist : $OUT/${TOP}_sys.v"
echo "Report  : $OUT/${TOP}_stat.txt"
tail -25 "$OUT/${TOP}_stat.txt"
