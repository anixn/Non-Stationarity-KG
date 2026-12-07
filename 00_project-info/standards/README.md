# Research Workflow Toolkit

A small, rule-based workflow for reproducible computational research. It is
written for researchers, not software teams, and works with R, Python, MATLAB,
or another scripted workflow.

**Toolkit version:** 3.7 — 2026-12-07

## Document map

Each rule has one home. Read only what the task needs.

| Need | Document |
|---|---|
| Set up, run, document, or hand over a project, including the data dictionary | [WORKFLOW.md](WORKFLOW.md) |
| Survey prior art, frame the gap, plan novelty and validation | [PRIOR_ART.md](PRIOR_ART.md) |
| Write or edit a manuscript, report, proposal, or response | [WRITING.md](WRITING.md) |
| Create, change, export, or check a figure | [FIGURES.md](FIGURES.md) |
| Verify a number, name, source, or claim, or record an audit | [VERIFICATION.md](VERIFICATION.md) |

The project templates are embedded in
[WORKFLOW.md — Templates](WORKFLOW.md#templates) and
[FIGURES.md — Template](FIGURES.md#template), so there are no separate template
files to maintain. Writing and communication standards are part of WRITING.md;
figure design and colour standards, including diagram and map conventions, are
part of FIGURES.md. Variable-level data documentation and its template live in
WORKFLOW.md R4. Verification rules and the claim-ledger format live in
VERIFICATION.md. Fixed assets referenced by the standard, including the
required north arrow, live in [`assets/`](assets/README.md).

`verify_toolkit.py` in the toolkit root checks the invariants listed in
VERIFICATION.md V5 (version strings, rule numbering, links, hex colours,
placeholders, known-bad and fixed-defect patterns, router lines) and MUST exit
0 before a release.

## Use in a project

1. Follow [WORKFLOW.md](WORKFLOW.md) rules R1–R10 and create only the numbered
   folders your first real files need.
2. Justify the study before building it: run the survey, state the gap, pass
   the novelty gate, and write the validation plan per
   [PRIOR_ART.md](PRIOR_ART.md) rules P1–P7.
3. Write and revise manuscripts, reports, proposals, and responses per
   [WRITING.md](WRITING.md) rules W1–W10.
4. Create the live project records from the embedded templates, including
   `01_data/DATA_DICTIONARY.md` once data are processed (WORKFLOW.md R4).
5. Verify numbers, names, sources, and cross-references per
   [VERIFICATION.md](VERIFICATION.md) rules V1–V7; keep the claim ledger and
   write any audit to a dated file.
6. Record the toolkit version in the project README. Keep one frozen toolkit
   copy in `00_project-info/standards/` **or** link a tagged release; do not
   maintain both as separate sources of truth.

Existing projects keep their working layout. Document the mapping in the
project README, use the numbered structure for all new material, and converge
only when files are moved for other reasons.

`create_project.bat` also writes a project-root `AGENTS.md` that routes AI
agents to the applicable standards. Keep it at the project root. Existing
projects can add the same router manually.

## Toolkit maintenance

- Change a rule only in its owning document.
- Update cross-references and the version when behaviour changes.
- Remove superseded documents rather than keeping parallel standards.
- Run `python verify_toolkit.py` after every edit; it must exit 0 before a
  release.
- Record each audit as `AUDIT-<object>-<date>.md` in the toolkit's `.audits/`
  folder (VERIFICATION.md V6).
- Keep examples only when they explain a rule that cannot be stated clearly
  in one sentence.
