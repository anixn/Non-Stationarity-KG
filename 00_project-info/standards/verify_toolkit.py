#!/usr/bin/env python3
"""verify_toolkit.py -- mechanical guardrail checker for the Research Workflow Toolkit.

Implements the automatable subset of VERIFICATION.md V5: version strings,
rule-ID integrity, cross-references, markdown links/anchors, hex codes,
placeholder scan, fixed-defect presence checks, and a configurable list of
known-bad patterns caught in past audits. Exit code 1 on any FAIL; warnings do
not fail the run.

Rule prefixes R/P/W/F are mandatory; V is validated when VERIFICATION.md is
present. D was the retired data prefix (its rules now live in WORKFLOW.md R4),
so a D rule heading is rejected while DATA.md is absent. AUDIT-*.md files are
excluded from version, rule and known-bad checks: audit defect IDs are not rule
IDs, and audit records quote the defects they document.

The checker proves that references resolve; it cannot prove that every pointer
is semantically correct. Audits check attribution (V2 tier 2). Project records
(README.md, PROJECT_STATUS.md, RUN_SUMMARY.md) need a project checker; this
script checks the standards copy.

Usage:  python verify_toolkit.py [toolkit_dir]   (default: this file's directory)
"""
import pathlib
import re
import sys

if hasattr(sys.stdout, 'reconfigure'):
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except (OSError, ValueError):
        pass

TOOLKIT = (pathlib.Path(sys.argv[1]) if len(sys.argv) > 1
           else pathlib.Path(__file__).resolve().parent)

fails, warns, infos = [], [], []


def fail(msg):
    fails.append(msg)


def warn(msg):
    warns.append(msg)


def info(msg):
    infos.append(msg)


def read(path):
    return path.read_text(encoding='utf-8-sig')


def rel(path):
    return path.resolve().relative_to(TOOLKIT.resolve()).as_posix()


ALL_MD = sorted(TOOLKIT.rglob('*.md'))
AUDIT_MD = [f for f in ALL_MD if f.name.startswith('AUDIT')]
STD_MD = [f for f in ALL_MD if f not in AUDIT_MD]

# --- 1. version strings: every "**Version:**"/"**Toolkit version:**" must match ---
readme = TOOLKIT / 'README.md'
if not readme.exists():
    fail('README.md is missing')
    version = date = None
else:
    m = re.search(r'\*\*Toolkit version:\*\*\s*(\d+\.\d+)\s*[—-]\s*'
                  r'(\d{4}-\d{2}-\d{2})', read(readme))
    if not m:
        fail('README.md: toolkit version line not found')
        version = date = None
    else:
        version, date = m.group(1), m.group(2)

if version:
    expected_ver = re.escape(version) + r'\s*[—-]\s*' + re.escape(date)
    ver_hits = []
    for f in STD_MD:
        for hit in re.finditer(r'\*\*(Toolkit version|Version|Standard):\*\*[^\n]*',
                               read(f)):
            ver_hits.append((rel(f), hit.group(0).strip()))
    bad_ver = [h for h in ver_hits if not re.search(expected_ver, h[1])]
    template_ok = [h for h in bad_ver if 'or a tagged release' in h[1]
                   and version in h[1]]
    for h in [h for h in bad_ver if h not in template_ok]:
        fail(f'version string mismatch in {h[0]}: {h[1]}')
    for name in ('WORKFLOW.md', 'PRIOR_ART.md', 'WRITING.md', 'FIGURES.md',
                 'VERIFICATION.md'):
        if not any(h[0] == name for h in ver_hits):
            fail(f'{name}: no version line found')
    n_exact = sum(1 for h in ver_hits if re.search(expected_ver, h[1]))
    info(f'version strings checked: {len(ver_hits)} '
         f'({n_exact} exact, {len(template_ok)} template form)')

# --- 2. rule IDs: every prefix must be defined and sequential, no gaps ---
defined = {}      # prefix -> list of ids found as headings
referenced = {}   # prefix -> ids referenced in prose
HEAD_RE = re.compile(r'^#{2,3}\s+([RPWFVD])(\d+)\s+—', re.M)
REF_RE = re.compile(r'\b([RPWFVD])(\d+)\b')

n_refs = 0
for f in STD_MD:
    text = read(f)
    for m in HEAD_RE.finditer(text):
        defined.setdefault(m.group(1), []).append(int(m.group(2)))
    for line in text.splitlines():
        if HEAD_RE.match(line):
            continue
        for m in REF_RE.finditer(line):
            n_refs += 1
            referenced.setdefault(m.group(1), set()).add(int(m.group(2)))

expected_ranges = {'R': range(1, 11), 'P': range(1, 8),
                   'W': range(1, 11), 'F': range(1, 10)}
if (TOOLKIT / 'VERIFICATION.md').exists():
    expected_ranges['V'] = range(1, 8)
if (TOOLKIT / 'DATA.md').exists():
    expected_ranges['D'] = range(1, 8)
elif defined.get('D'):
    fail('D rule headings found, but DATA.md is retired and absent: '
         f'{defined["D"]} (data rules live in WORKFLOW.md R4)')

for p, rng in expected_ranges.items():
    got = defined.get(p, [])
    if got != list(rng):
        fail(f'rule headings for {p}: expected {list(rng)}, found {got}')
for p, refs in referenced.items():
    if p not in expected_ranges:
        fail(f'rule reference to unowned prefix {p}: {sorted(refs)}')
        continue
    for ref in sorted(refs):
        if ref not in expected_ranges[p]:
            fail(f'dangling rule reference {p}{ref} (no such heading)')
ranges_txt = ', '.join(f'{p}1-{p}{list(rng)[-1]}'
                       for p, rng in sorted(expected_ranges.items()))
info(f'rule headings sequential: {ranges_txt}; '
     f'{n_refs} in-text references checked')

# --- 3. markdown links: relative targets and anchors must exist ---
def slug(heading):
    # GitHub keeps a hyphen for every space, so "R5 — Title" -> r5--title.
    s = heading.strip().lower()
    s = re.sub(r'[^\w\s-]', '', s)
    return s.replace(' ', '-')


heads = {rel(f): {slug(m.group(1)) for m in re.finditer(r'^##+ (.+)$', read(f), re.M)}
         for f in ALL_MD}
n_links = 0
for f in ALL_MD:
    text = read(f)
    for m in re.finditer(r'\]\(([^)]+)\)', text):
        target = m.group(1)
        n_links += 1
        if target.startswith(('http://', 'https://', 'mailto:', 'ftp:')):
            continue
        fname, _, anchor = target.partition('#')
        source = f.parent if fname else f.parent
        target_path = (source / fname).resolve() if fname else f.resolve()
        if fname and not target_path.exists():
            fail(f'{f.name}: broken file link -> {target}')
            continue
        if anchor:
            key = rel(target_path)
            if anchor.lower() not in heads.get(key, set()):
                fail(f'{f.name}: broken anchor -> {target}')
info(f'markdown links checked: {n_links}')

# --- 4. hex colour literals must be valid ---
hex_bad = []
n_hex = 0
for f in ALL_MD:
    for m in re.finditer(r'`#([0-9A-Fa-f]{1,8})`', read(f)):
        n_hex += 1
        if len(m.group(1)) != 6:
            hex_bad.append((f.name, m.group(0)))
if hex_bad:
    fail(f'invalid hex codes: {hex_bad}')
else:
    info(f'hex colour literals checked: {n_hex}')

# --- 5. placeholder scan (inline code spans excluded: rules list the patterns) ---
PH = re.compile(r'\b(TODO|TBD|FIXME|XXX|待补充)\b|【[^】]*】|to be completed', re.I)
ph_hits = [(f.name, m.group(0)) for f in STD_MD
           for m in PH.finditer(re.sub(r'`[^`]*`', '', read(f)))]
if ph_hits:
    warn(f'placeholder-like strings found: {ph_hits}')
else:
    info('no placeholder strings (TODO/XXX/【】/TBD)')

# --- 6. known-bad patterns from past audits (extend this list each audit) ---
KNOWN_BAD = [
    (r'Geof_Abstracts',
     'nonexistent database name; use GeoRef or GEOBASE '
     '(audit closure table, prior defect PD1)'),
    (r'Kleměs',
     'misspelled surname; correct form is Klemeš '
     '(audit closure table, prior defect PD2)'),
    (r'scientific validation \(WORKFLOW\.md R6\)',
     'wrong rule pointer; the rule lives in R5 '
     '(audit closure table, prior defect PD3)'),
]
known_hits = 0
for f in STD_MD:
    for pat, why in KNOWN_BAD:
        for m in re.finditer(pat, read(f)):
            known_hits += 1
            fail(f'{f.name}: known-bad pattern {m.group(0)!r} -- {why}')
info(f'known-bad patterns checked: {len(KNOWN_BAD)} ({known_hits} found)')

# --- 6b. fixed defects whose recurrence is an omission, not a string ---
fixed = []
fixed_total = 0


def expect(condition, message):
    global fixed_total
    fixed_total += 1
    if condition:
        fixed.append(message)
    else:
        fail(f'fixed-defect guard: {message}')


figures = read(TOOLKIT / 'FIGURES.md') if (TOOLKIT / 'FIGURES.md').exists() else ''
tol = re.search(r'\*\*Paul Tol Muted.*?(?=\n- \*\*|\n\n)', figures, re.S)
canonical_tol = {'CC6677', '332288', 'DDCC77', '117733', '88CCEE',
                 '882255', '44AA99', '999933', 'AA4499'}
tol_block = tol.group(0) if tol else ''
tol_list = '\n'.join(line for line in tol_block.splitlines()
                     if not line.lstrip().startswith('('))
tol_values = set(re.findall(r'#([0-9A-Fa-f]{6})', tol_list))
expect(tol_values == canonical_tol,
       'Tol Muted lists all nine canonical colours, including #DDCC77')

workflow = read(TOOLKIT / 'WORKFLOW.md') if (TOOLKIT / 'WORKFLOW.md').exists() else ''
struct = re.search(r'## Structure\n(.*?)\n## Manual steps', workflow, re.S)
struct_text = struct.group(1) if struct else ''
expect(all(row in struct_text for row in
           ('`00_project-info/`', '`06_references/`', '`07_archive/`')),
       'README template Structure table covers 00-07')

bat = TOOLKIT / 'create_project.bat'
if bat.exists():
    bat_text = bat.read_text(encoding='utf-8', errors='replace')
    expect('COM[1-9\\u00B9\\u00B2\\u00B3]' in bat_text,
           'reserved-name guard covers superscript COM/LPT variants')

prior = read(TOOLKIT / 'PRIOR_ART.md') if (TOOLKIT / 'PRIOR_ART.md').exists() else ''
expect('Klemeš' in prior, 'Klemeš is spelled correctly')
expect('scientific validation (WORKFLOW.md R5)' in prior,
       'the validation statement points to R5')
expect(bool(re.search(r'Calibration/tuning and validation sets MUST be\s+'
                       r'disjoint \(WORKFLOW\.md R5\)', prior)),
       'the split statement points to R5')

writing = read(TOOLKIT / 'WRITING.md') if (TOOLKIT / 'WRITING.md').exists() else ''
expect('| Flesch Reading Ease | 30–45 |' in writing,
       'Flesch target is 30-45 with the difficult band label')
expect('MUST NOT be used in manuscript' in writing,
       'the em-dash ban states its manuscript scope')

expect('01_data/DATA_DICTIONARY.md' in workflow
       and '### DATA_DICTIONARY template' in workflow,
       'the data dictionary and its template live in WORKFLOW.md')
info(f'fixed-defect presence checks: {len(fixed)}/{fixed_total} present')

# --- 7. router names every routed standard ---
if bat.exists():
    route_lines = [line for line in bat_text.splitlines()
                   if '00_project-info/standards/' in line
                   and line.strip().startswith('echo')]
    for name in ('WORKFLOW.md', 'WRITING.md', 'FIGURES.md',
                 'PRIOR_ART.md', 'VERIFICATION.md'):
        if not any(name in line for line in route_lines):
            fail(f'create_project.bat: router does not route {name}')
    if not fails:
        info('router routes the five routed standards')

# --- 8. style-consistency report (advisory only) ---
em = {}
for f in STD_MD:
    n = len(re.findall('—', read(f)))
    if n:
        em[rel(f)] = n
info('em-dash counts (advisory; W3 bans them in manuscripts, toolkit prose '
     'still uses them): ' + ', '.join(f'{k}={v}' for k, v in sorted(em.items())))

print('=' * 62)
for msg in fails:
    print(f'FAIL  {msg}')
for msg in warns:
    print(f'WARN  {msg}')
for msg in infos:
    print(f'info  {msg}')
print('=' * 62)
print(f'result: {len(fails)} FAIL, {len(warns)} WARN '
      f'({"CLEAN" if not fails else "NOT CLEAN"}) against {TOOLKIT.name}')
sys.exit(1 if fails else 0)
