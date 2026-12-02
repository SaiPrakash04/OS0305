# OS0305 architecture

8x8 unsigned approximate multiplier, gate-level. Partial product `pp[8*r+c] = a[c] & b[r]` has weight `r+c`
(`pp[0]` drives `o[0]` directly). Output is 16 bits (255 x 255 = 65025).

## Cells
| Cell | Function | Exact? |
|------|----------|--------|
| `fa` | full adder | yes |
| `conv_comp` | 4:2 compressor with carry-in (two chained `fa`); `cout`/`carry` weight+1, `sum` weight | yes |
| `appr_comp` | approximate 4:2 compressor, no carry-in; outputs `cb` (weight+1), `sb` (weight) | **no** |

## Reduction tree (all cells combine bits of the same weight)
| Stage | Columns | Cells |
|-------|---------|-------|
| 1 | w2 | `f1` (fa) |
| 1 | w3..w5 | `f2`,`f3`,`f4` (appr) |
| 1 | w6 | `f5` (appr), `f6` (fa) |
| 1 | w7..w9 | `f7`..`f12` (conv/fa) |
| 1 | w10..w13 | `f13`..`f16` |
| 2 | w4 | `s1` (fa) |
| 2 | w5, w6 | `s2`, `s3` (appr) |
| 2 | w7..w10 | `s4`..`s7` (conv chain, carry-in from previous column) |
| 2 | w11..w13 | `s8`,`s9`,`s10` (fa) |
| 3 | w1..w15 | ripple-carry adder `t1`..`t14b`, `t15` |

Approximation comes only from the six `appr_comp` instances: `f2`..`f5`, `s2`, `s3`.

## Fixes relative to the original source
- `f1` used `pp[11]` (weight 4, already used by `f3`) -> `pp[9]`.
- `s2` used `pp[50]` (weight 8) -> `pp[40]` (weight 5).
- `s5` reused `ca[1]`,`sc[1]` and left `ca[3]`,`sc[3]` unused.
- Stage 2/3 paired each compressor's carry with its own sum at the same weight; carries now go one column up.
- `t2` and `t3` both drove `o[2]`.
- Output widened from 15 to 16 bits.

## Verification
- `make -C test wiring`: replaces `appr_comp` with a model that is exact except for input 1111, and checks all 65,536 products against `a*b` minus the known deficit. Proves weights/wiring.
- `make -C test test`: exhaustive run with the real cells; reports ER, MED, NMED, MRED, MSE.
- `make -C test top`: registered wrapper matches the core with 2-cycle latency.

## Open item
The supplied `appr_comp` has `sb = xnor(x1,x2) | xnor(x3,x4)`, which is 1 for all-zero inputs, so 0 x b is not 0
(result 120). Confirm the intended truth table against the source paper, then update `src/appr_comp.v`.

## Single-file release
`release/OS0305_all.v` is generated from `src/` by `scripts/make_single.py` (`make -C test single`). CI fails if it is out of date.
