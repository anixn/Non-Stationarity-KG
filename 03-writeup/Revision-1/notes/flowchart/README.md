# Study flowchart (pele + R Markdown)

An end-to-end map of the pipeline: five Mermaid flowcharts rendered with
[pele](https://pele.run) and knitted to a single HTML page, followed by a
stage-by-stage table and a short list of the reproducibility guarantees.

| File | Purpose |
|---|---|
| `study_flowchart.Rmd` | Source. Each diagram is Mermaid text inside a `<pre class="mermaid">` block. |
| `mermaid_head.html` | Pele loader (local `pele.global.js` if present, jsDelivr otherwise), project palette, CSS. |

## Render

```powershell
cd 03-writeup/Revision-1/notes/flowchart
Rscript -e "rmarkdown::render('study_flowchart.Rmd', output_file='study_flowchart.html')"
```

The page is self-contained except for pele: place `pele.global.js` next to the
`.Rmd` for an offline build, or leave it out and the header pulls
`https://cdn.jsdelivr.net/npm/pele@1/dist/pele.global.js`. Every diagram has
zoom controls (`+`/`-`, double-click, Ctrl/Cmd + wheel).

`pele.global.js` is not committed (a 716 KB generated dependency); the figure
specification in `../latex-v2/figure-spec/README.md` records the same CDN path.

## What the five diagrams cover

1. Master map: stages 00 to 10 plus the validation branches.
2. Data, calibration and the parameter pools (02, 03, 05, 06).
3. The scenario engine (07): 121 cells x 2 frameworks x 50 sets, member classes.
4. Threshold estimation and the two bands (08, 08b).
5. Validation, sensitivity and reporting (09, 11, 14, 15, 10).
