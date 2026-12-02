# SCL 1.2 um (C1D) flow notes for OS0305

Findings from the eChipHub VM (OpenLane 1 container, OpenROAD 26Q4, KLayout, Magic, Netgen).

## Kit facts
- PDK root: `~/my_dtech/Open_Source_SCL_1.2micron_PDK_digital/open_source_scl_c1d/open_pdks/sclc1d`
- Core cells: `digital_c1d/lib/c1d_core_{min,typ,max}.lib`, `lef/core_c1d.lef`, `lef/tech_c1d.lef`, models `verilog/c1d.v`
- Pads: `lef/io_c1d.lef`, `lib/scl1u_pads_{min,typ,max}.lib` (IPAD20, OPAD02, BPD2xx, PVDD01, PVSS01), `lef/corner_c1d.lef` (CORNER)
- Two routing layers only (metal1 horizontal pitch 4.0, metal2 vertical pitch 4.2); site `CORE`, row height 48.7 um; 5 V supply
- No full-adder / half-adder cell: `fa` is built from XOR/XNR/NAND/NOR/AND/OR
- The PDK's own `libs.tech/openlane/*/config.tcl` is a template with stale entries (LIB_SYNTH points to the pad lib,
  cells `inv0d1`/`bufbd1`, `corner.lef`); do not use it unchanged.
- Flow = OpenLane 1 container + per-step Tcl scripts in `scripts_template/` (floorplan, pdn, pad placement, placement,
  CTS, routing, STA). CTS can be skipped for a combinational design.

## Plan for this design
1. Chip top = combinational core `OS0305` inside a pad ring (16 input pads, 16 output pads, power/ground pads).
   `OS0305_top` (registered) stays as an optional variant.
2. Synthesis: `bash scripts/run_synth.sh` -> `build/OS0305_sys.v`, `build/OS0305_stat.txt`.
3. Gate-level simulation: `bash scripts/run_gl_sim.sh` (results must equal the RTL run exactly).
4. Pad-level wrapper, floorplan, PDN, pad placement, placement, routing, RCX, STA, DRC/LVS: pending (needs the pad-frame
   document and pad pin names).

## Tested so far
`scripts/run_synth.sh` was tested only with a stand-in library (370 cells, gate-level results identical to RTL).
It has not yet been run against the real `c1d_core_typ.lib`. Known risk: ABC needs a buffer cell in the library;
the real library's only candidate seen so far is `DELBUF`.
