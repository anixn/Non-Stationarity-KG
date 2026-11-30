# Research Workflow Toolkit

A small, rule-based workflow for reproducible computational research. It is
written for researchers, not software teams, and works with R, Python, MATLAB,
or another scripted workflow.

**Toolkit version:** 3.0 — 2026-11-28

## Document map

Each rule has one home. Read only what the task needs.

| Need | Document |
|---|---|
| Set up, run, document, or hand over a project | [WORKFLOW.md](WORKFLOW.md) |
| Create, change, export, or check a figure | [FIGURES.md](FIGURES.md) |
| Build the optional local dashboard | [DASHBOARD_RULE.md](DASHBOARD_RULE.md) |

The project templates are embedded in
[WORKFLOW.md — Templates](WORKFLOW.md#templates) and
[FIGURES.md — Template](FIGURES.md#template), so there are no separate template
files to maintain.

`dashboard_template.html` and `update_dashboard.py` support the optional
dashboard. They are not required for a reproducible project.

## Use in a project

1. Follow [WORKFLOW.md](WORKFLOW.md) rules R1–R10 and create only the folders
   your first real files need.
2. Create the live project records from the embedded templates.
3. Record the toolkit version in the project README. Keep one frozen toolkit
   copy in `00_project-info/standards/` **or** link a tagged release; do not
   maintain both as separate sources of truth.

Existing projects keep their working layout. Document the mapping in the
project README instead of moving files only to match this toolkit.

## Toolkit maintenance

- Change a rule only in its owning document.
- Update cross-references and the version when behaviour changes.
- Remove superseded documents rather than keeping parallel standards.
- Keep examples only when they explain a rule that cannot be stated clearly
  in one sentence.
