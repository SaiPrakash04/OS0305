#!/usr/bin/env bash
# Collects tool versions and locates the SCL 1.2um PDK files inside your VM.
# Usage:  bash scripts/inspect_pdk.sh [extra_search_dir ...]    -> writes pdk_report.txt
# It only reads the file system; it changes nothing.
OUT=pdk_report.txt
{
echo "### date: $(date)"; echo "### host: $(uname -a)"
echo; echo "### environment"; env | grep -Ei 'pdk|openlane|openroad|yosys|magic|klayout|scl' | sort
echo; echo "### tool versions"
for t in "yosys -V" "openroad -version" "openlane --version" "flow.tcl -help" "klayout -v" "magic --version" "netgen -help" "sta -version" "iverilog -V" "verilator --version" "python3 --version" "docker --version"; do
  bin=${t%% *}
  if command -v "$bin" >/dev/null 2>&1; then echo "--- $t"; timeout 20 $t 2>&1 | head -3; else echo "--- $bin : NOT FOUND"; fi
done
echo; echo "### candidate PDK directories"
ROOTS="${PDK_ROOT:-} $HOME /opt /usr/share /usr/local /home $*"
for r in $ROOTS; do [ -d "$r" ] && find "$r" -maxdepth 5 -type d \( -iname '*scl*' -o -iname '*1p2*' -o -iname '*1.2u*' -o -iname '*1u2*' \) 2>/dev/null; done | sort -u | head -40
echo; echo "### PDK file inventory (for each candidate dir)"
for d in $(for r in $ROOTS; do [ -d "$r" ] && find "$r" -maxdepth 5 -type d -iname '*scl*' 2>/dev/null; done | sort -u | head -10); do
  echo "=== $d"
  for ext in lib lef tlef gds gds.gz v spice spi cdl mag tech lyp lyt lvs drc sdc tcl json yaml; do
    n=$(find "$d" -type f -name "*.$ext" 2>/dev/null | wc -l)
    [ "$n" -gt 0 ] && { echo "  .$ext : $n file(s)"; find "$d" -type f -name "*.$ext" 2>/dev/null | head -4 | sed 's/^/      /'; }
  done
done
} > "$OUT" 2>&1
echo "Wrote $OUT  - please paste its contents (or attach it) back to Claude."
