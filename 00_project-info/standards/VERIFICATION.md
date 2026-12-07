# Verification and Fact-Audit Standard

**Version:** 3.7 — 2026-12-07  
**Scope:** every number, date, name, citation, external fact, and cross-reference
in anything a toolkit-governed project produces, and in the toolkit documents
themselves. Written for projects whose drafting, checking, or summarising is
done by LLM agents.

This document owns verification. The other standards say what a correct
project looks like; none of them can make an agent *truthful about numbers*.
Models fail quietly: they round, guess, misremember a source, invent a
plausible database name, or put the diacritic on the wrong letter. Rules that
only describe the desired behaviour do not catch this. Verification therefore
has to be a **recorded, repeatable act**, partly mechanical (a script that
either passes or fails), partly human judgement, and its evidence must be kept
where a later reader can re-run it.

`MUST`, `SHOULD`, and `MAY` have the meanings defined in
[WORKFLOW.md](WORKFLOW.md). Project execution and data-dictionary rules live
only in [WORKFLOW.md](WORKFLOW.md); prior-art and validation rules live only in
[PRIOR_ART.md](PRIOR_ART.md); writing rules live only in [WRITING.md](WRITING.md);
figure rules live only in [FIGURES.md](FIGURES.md).

## V1 — Keep a claim ledger for every deliverable

- Every number, date, proper name, unit conversion, external fact, and
  bibliographic detail that enters a deliverable MUST have one row in a claim
  ledger: the claim, its location, its source, the check performed, and the
  result.
- A source is a file path the agent read in the current session, an output or
  log produced by a run, or an external URL opened during the session.
  Memory, general impression, and "it is generally known" are not sources.
- A claim with no traceable source MUST NOT be written. If it is genuinely
  needed, it is marked as an assumption in the text and as `UNVERIFIABLE` in
  the ledger (V6).
- The ledger lives beside the deliverable (for example
  `05_documents/verify_<deliverable>.md`) or, for project-level claims, in
  `PROJECT_STATUS.md` per WORKFLOW.md R7. One home per deliverable; never two.

## V2 — Verify in four tiers, cheapest first

| Tier | What it covers | Method | Recorded evidence |
|---|---|---|---|
| 1 — Arithmetic | Totals, ratios, conversions, percentages, geometry | Computed by script, never in the model's head; the printed result is the evidence | Script path + printed values |
| 2 — Internal consistency | Cross-references, rule IDs, anchors, version strings, units, stage lists, duplicate content | Mechanical sweep (V5 checker); reproducible grep patterns | Checker output |
| 3 — External facts | Database, tool, and site names; palette values; standards and thresholds attributed to outside bodies | Opened against the source; URL and access date recorded | URL + access date + the value found |
| 4 — Bibliographic | Author names (including diacritics), years, DOIs, venues, quoted results | DOI/record resolved; spelling checked against the publisher's own page | Resolved DOI/URL |

- Verification is done in tier order: recompute before searching, search
  before citing. A claim that fails a cheaper tier never advances.
- A value taken from a source MUST be copied and compared character by
  character, not retyped from the model's recall of it.

## V3 — Sweep the document, not the memory

An audit or a final check MUST be performed on the file as it exists now:

1. Extract every numeral, date, and named entity mechanically with grep or an
   equivalent; the V5 checker covers internal consistency only. Nothing is
   skipped because the writer forgot writing it.
2. Classify each extract: arithmetic, internal, external, bibliographic, or
   decorative (rule IDs, example values marked as placeholders).
3. Verify per V2 and add the ledger row.
4. Rerun the sweep after **every** content edit; an audit of the previous
   version is not an audit.
5. Auditing from memory of what was written is prohibited; the sweep exists
   because memory is the failure mode being guarded against.

## V4 — Gate LLM-written text

- An agent MUST NOT write a number into a deliverable without naming, in the
  session transcript or ledger, the file or output it read that number from
  this session.
- Before a deliverable is declared finished, the agent MUST (a) run the V5
  mechanical checker on the standards copy, and the project's own checker on
  the project records, (b) re-read the finished file against the original
  request line by line, and (c) state in the run entry which checks ran and
  which did not (WORKFLOW.md R8).
- For substantive deliverables, a second pass with a fresh context MUST audit
  the text adversarially: its only task is to find wrong numbers, invented
  sources, and overstated claims. The author of a text is never its only
  verifier.
- Treat these as distrust signals requiring a ledger row before use: round
  plausible numbers, ranges where the source has one value, citations the
  ledger cannot resolve, and any fact the agent "remembers" without a source.

## V5 — Keep the mechanical checks green

The toolkit ships `verify_toolkit.py` in its root. It uses only the Python
standard library, exits 0 when clean, and can be rerun after every edit. It
MUST exit 0 before any toolkit release and SHOULD be run after every toolkit
edit. It currently verifies:

| Check | Rule |
|---|---|
| Version strings identical in all standard documents and templates | README.md, all standards |
| Rule headings present and sequential (R1–R10, P1–P7, W1–W10, F1–F9, V1–V7; a retired `D` heading is rejected) | each owning document |
| Every in-text rule reference resolves to an existing heading | V2 tier 2 |
| Relative links and anchors resolve | README.md document map and all standards |
| `#RRGGBB` literals are valid hex | FIGURES.md colour system |
| Placeholder strings (`TODO`, `XXX`, `TBD`, `【…】`) are reported | any document |
| Known-bad patterns stay absent and fixed defects stay present | V7 |
| Router names every routed standard | create_project.bat |
| Em-dash inventory (advisory) | WRITING.md W3 scope |

- Every audit that finds a defect whose recurrence is a forbidden string adds
  that pattern to the checker's known-bad list, with a pointer to the audit
  record. A fixed pattern stays in the list as an absence test: the run is
  clean while the defect is gone and fails if it returns. Omission defects (a
  missing colour, a missing table row, a missing regex alternative) get a
  presence check instead, so the fix cannot quietly disappear. The audit that
  required the fix records it.
- Dated `AUDIT-*.md` records are excluded from version, rule, known-bad, and
  placeholder checks, because they quote the defects they document.
- The checker proves that a reference resolves, not that it attributes the
  statement to the right rule; attribution is an audit judgement (V2 tier 2).
- Projects copy the same principle: a project checker SHOULD check the
  project's own invariants (units present in table headers, seed recorded,
  checksums match, figure stems exist on disk, every results-table column
  appears in the data dictionary).

## V6 — Record the audit as an artefact

An audit MUST be written to a file (`AUDIT-<object>-<date>.md`), never left
in chat. Minimum structure:

1. **Header**: object, version/commit, date, auditor, method, standard
   followed.
2. **Result summary**: counts by status and the numbered defect list, with
   location, evidence, and the exact fix.
3. **Claim ledger**: grouped tables; one row per claim.
4. **Unverifiable items**: what could not be checked and why.
5. **Re-audit triggers**: what would force a re-run (V7).

Defect IDs are audit-local and never reuse a rule prefix; the retired data
prefix is not revived as a rule ID.

For the toolkit, keep the file in `.audits/` at the toolkit root. For a
project, keep it with the deliverable (for example `05_documents/`) and never
inside `00_project-info/standards/`, so a dated record never becomes a
standard. `create_project.bat` excludes `.audits/` and `AUDIT-*.md` from the
frozen standards copy for the same reason.

Ledger statuses, and only these:

| Status | Meaning |
|---|---|
| `PASS` | Check performed; evidence recorded; claim holds |
| `FAIL` | Check performed; claim is wrong; defect raised |
| `WARN` | Claim holds in substance but is imprecise, incomplete, or undocumented as a deviation |
| `UNVERIFIABLE` | No accessible source; the claim is removed, or labelled as an assumption wherever it is used |

## V7 — Re-verify on trigger

A re-audit MUST be run when any of these occurs:

- the toolkit version changes, or a rule, template, or asset is edited;
- a `FAIL` or `WARN` is fixed (fix re-checked before the known-bad pattern
  leaves the checker);
- an external fact the standard depends on changes (tool renamed, URL moved,
  palette revised);
- the model or agent framework used for drafting changes: a new model is a
  new failure surface and needs at least one fresh audit of a representative
  deliverable.

## Core principle

Verification is not a mood of carefulness; it is an artefact. A number is
verified when a script or an opened source says so, the ledger row exists,
and a later reader can re-run the check. Anything less is the quiet failure
this standard exists to catch.
