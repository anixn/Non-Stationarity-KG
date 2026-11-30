# Optional Research Dashboard Rule

**Version:** 3.0 — 2026-11-28

Use this only when a local orientation page is useful. A dashboard is generated
from project records; it is not a file manager or a second source of project
truth.

## 1. Files and command

Place these files in the project root:

- `dashboard_template.html` — presentation and browser rendering.
- `update_dashboard.py` — standard-library-only generator.
- `index.html` — generated output; never hand-edit it.

```powershell
python update_dashboard.py
python update_dashboard.py --watch
```

The generator MAY support `--root <project>` for testing. Watch mode is local
and optional.

## 2. Sources and precedence

Read only existing project files:

| Source | Content |
|---|---|
| `PROJECT_STATUS.md` | Title, question, objectives, stage/evidence states, metrics, findings, current session |
| `RUN_SUMMARY.md` | Latest run heading and result |
| `FIGURES.md` | Figure count, if present |
| `README.md` | Folder descriptions and project navigation |
| Actual directory | File counts and link existence |

The toolkit 3.0 templates in `WORKFLOW.md` provide the expected section names.
If a section is absent, omit its content or show `Not recorded`. Never infer
progress, findings, validation, or completion from file existence alone.

## 3. Minimal page

Include only:

1. **Header** — title, subtitle, generated timestamp, current-status badge.
2. **Overview** — research question, short summary, three to five objectives.
3. **Metrics** — up to four values from the status metrics table, each with a
   source. Omit this section when no sourced metrics exist.
4. **Structure** — four to six main working areas, one sentence each, actual
   recursive file counts, and a few valid relative links.
5. **Status** — stage table plus computational, validation, and interpretation
   states. Keep these states distinct.
6. **Findings** — up to three sourced headline rows and concise bullets from
   the status file. Do not duplicate a finding as both a headline and a bullet.
7. **Documents** — six to ten existing relative links.
8. **Footer** — generator name and real counts.

Do not add full inventories, task boards, resource grids, or application launch
buttons unless explicitly requested.

## 4. Visual rules

Use the existing warm, self-contained style in `dashboard_template.html`:

- Background `#f6f1e9`; surface `#fffdf8`; text `#332b24`.
- Thin borders, restrained rounded panels, no decorative imagery.
- Embedded OpenMono regular/bold with a local monospace fallback.
- Body 17 px; detail text at least 12 px; H1 26–34 px; H2 19 px.
- Custom list markers only; each item shows exactly one marker.
- No external font, CDN, cloud service, or unnecessary animation.

## 5. Integrity and technical requirements

The generator MUST:

- Use only the Python standard library.
- Derive every displayed value, count, status, and finding from real sources.
- Contain no project-specific titles, numbers, folder definitions, or claims.
- Exclude `.git`, `__pycache__`, and `*.pyc` from counts and watch signatures.
- Verify links exist, keep them relative, and URL-encode each path segment.
- Escape HTML and embed JSON safely, including `<`, `>`, `&`, and Unicode line
  separators.
- Replace `__DATA_JSON__`, `__FONT_REGULAR__`, and `__FONT_BOLD__` exactly once.
- Preserve all project inputs and directory structures.
- Write a self-contained `index.html` and work at desktop/tablet widths.

Before delivery, verify:

- [ ] No placeholder, invented, or hard-coded project content remains.
- [ ] Counts match the directory and all links exist.
- [ ] Empty sections are omitted rather than filled with plausible text.
- [ ] Lists show one marker; there is no horizontal page overflow.
- [ ] The browser console has no errors and no network dependency is required.
- [ ] Existing project files are unchanged except the generated `index.html`.

## 6. Reusable build instruction

> Build the optional minimal research dashboard for `<PROJECT_ROOT>` using
> `DASHBOARD_RULE.md`. Use the project status, run summary, figure register,
> README, and actual directory as sources. Generate `index.html` from
> `dashboard_template.html` and `update_dashboard.py`; do not hand-edit output.
> Include only the sections in §3. Never invent or hard-code project content.
> Preserve the existing project structure and verify every count and link.
