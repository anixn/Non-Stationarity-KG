# Strict-screening sensitivity run

Run with **KGE >= 0.6** and **|PBIAS| <= 10%** (the main manuscript uses
KGE >= 0.5 and |PBIAS| <= 25%). Produced by:

```powershell
Rscript 01-analysis/R/run_strict_screen.R
```

The wrapper sets `TSFT_REV_DIR=02-outputs/revision_strict`, filters the
behavioural sets, rebuilds the climate-zone pools, reruns the 121-cell
scenario grid and recomputes the thresholds. Only compact summary products
are tracked in git; the full `scenarios/cells/` tree and the filtered psets
remain local.

## Result (MAR, 121 paired catchments)

| Metric | Value |
|---|---:|
| Changed threshold | 97 (80.2%) |
| Higher / lower / equal | 50 / 47 / 24 |
| Median Delta P | 0 |
| Slope | 0.632 |
| R^2 | 0.659 |
| Mean SPF threshold | 0.742 |
| Mean CZIPEF threshold | 0.737 |

Fallback <= 10% subset: n = 107, 88 change (82.2%), slope 0.615, R^2 0.593.
The strict screen removes the four singleton-support classes (BSk, Dsa, Dsc,
ET); the improvement in agreement from R^2 = 0.14 to 0.66 reinforces the
singleton-support result in the main text.
