# AUDIT.md — audit findings, decisions and remediation status

Full-project audit: 2026-12-05/06, after the Overleaf → local (latexmk + Makefile) migration.
Agreed scope: migration completeness, build tooling, repo health, LaTeX-level integrity.
Out of scope by owner decision: pedagogy and content depth — that backlog stays in `Notas.txt`.

**How to use this file.** One section per item, numbered as in the review conversation.
Each section records the PROBLEM as found by the audit, the OWNER'S RESPONSE, the DECISION
and the STATUS. Problem/response text is the record — do not rewrite it; only STATUS changes.
A future session should read this file first and work the QUEUED items in the lanes described
under "Session execution plan".

Status legend:

- `QUEUED` — to be fixed in this working session (implementation plan included)
- `DONE` — implemented and verified in this working session (see "Session log")
- `NEXT TURN` — scheduled for the next turn, small
- `RECORDED` — deferred deliberately; plan recorded here to be executed later
- `CLOSED` — decision taken; nothing to implement
- `DROPPED` — dismissed by the owner, or already resolved by the repo state

---

## Status checklist

| #  | Item | Status |
|----|------|--------|
| 1  | NOTICE / third-party media licensing | RECORDED |
| 2  | Cross-course bib/code wiring + dead `.bib` copies | DONE |
| 3  | Makefile: filenames interpolated into shell/make syntax | DONE |
| 4  | `guard-clean` denylist bypass (`rm -rf` risk) | DONE |
| 5  | `info_curso` sheets duplicate + contradict each level | DROPPED |
| 6  | 9 placeholder `\ref{...}` in `06_Complementos.tex` | DROPPED |
| 7  | README + Makefile documentation | RECORDED (spec below) |
| 8  | Stale `full.tex` references | DONE |
| 9  | `config/LICENSE` scope names non-existent `header-alt` | DONE |
| 10 | Non-ASCII path `03_memoria_dinámica/` + naming convention | DONE (convention renames rejected by owner) |
| 11 | `.gitignore` depth rules + template rule review | DONE |
| 12 | Makefile robustness (bname collision, goal validation, etc.) | DONE |
| 13 | Personal-data exposure (machine fingerprint, commit email) | DONE (Makefile part; noreply email is owner's call) |
| 14 | `.gitkeep` sweep in non-empty dirs | DONE |
| 15 | Toolchain naming in docs, CI decision | CLOSED / partial pending (CI) |
| 16 | Repo is public | CLOSED (fact) |
| 17 | Current edition is 2027-1 | CLOSED (fact) |
| 18 | PDFs unpublished on purpose → GitHub Releases later | RECORDED + CLOSED |

---

## Session execution plan (QUEUED items)

- **Lane A — `fractal-architect` (Makefile only):** items #2-structural, #3, #4, #12,
  #13 (Makefile comment trim), #8 (Makefile comments only). Single coherent design pass
  over `Makefile`, with the edge-case test matrix run and its results recorded here.
- **Lane B — `fractal-slave` (content paths + repo hygiene):** items #2-content (bib
  curation + repointing), #8 (`.tex` comments only), #9, #10. No Makefile edits — that
  file belongs to Lane A. Verifies statically (grep/diff); does not run `make`, since
  Lane A edits the Makefile concurrently.
- **Verification pass (serial, after both lanes):** `make LOCAL= all` from a clean state,
  22/22 documents, zero errors/undefined refs; cross-check of the `.bib` end state above;
  re-run of Lane A's edge-case matrix; results checked in here.
- **Next turn:** item #14 (`.gitkeep` sweep).
- **Still in conversation:** item #11's rule-by-rule `.gitignore` posture (A/B/C) — the
  owner picks per rule group before Lane B or a small follow-up touches `.gitignore`.

---

## Items

### #1 — NOTICE / third-party media licensing `[RECORDED]`

**Problem (audit: major, gates public release).** `NOTICE:16-34` covers only two
institutional logos, at paths that no longer exist (`media/logos/…` vs the real
`shared-media/logos/…`), and its second entry is an unfilled placeholder. Bundled
third-party images sit outside both `LICENSE` and `NOTICE`: TIOBE index charts
(`basic/media/02_C/tiobe-*.{png,jpeg}`), Stack Overflow survey charts, the Octoverse chart,
`google-trends.png`, `speed-comparison.png` (from `niklas-heer/speed-comparison`), and
`intermediate/media/03_memoria_dinámica/memoria.png` (third-party blog). `LICENSE:4-8`
asserts CC BY-NC-SA over "original educational content", which a reader takes as covering
everything not carved out. Provenance of `basic/media/presentaciones/*.pdf` was unverified.

**Owner response.** Plan is to change all web-taken content to be own material; for the
TIOBE situation specifically: explicitly remove the images taken from their site and
replace them with own ones. Filling the MANIFEST about content (full accreditation
research) is pending and will be handled later, in a document-writing session or a session
dedicated to that labor. The `basic/media/presentaciones/*.pdf` are totally the owner's —
presentations made 100% originally. (This closes the audit's "provenance unverified" note.)

**Decision.** RECORDED — remediation is planned and understood; not blocking this session.
Note for the record: the repo is public (#16), so those images are already published today;
remediation timing is the owner's call.

**Plan when picked up.**
1. Replace TIOBE / Stack Overflow / Octoverse / Google Trends charts with own-authored
   charts built from the cited public data (recommended) or link-only references. Citation
   in captions is good practice but is not a redistribution grant.
2. Fix `NOTICE`: correct logo paths to `shared-media/logos/`, resolve the placeholder
   section, and add one entry per remaining third-party file (`memoria.png` source,
   `speed-comparison.png` license).
3. Dedicated MANIFEST/accreditation session for full content attribution research.

### #2 — Cross-course bibliography/code wiring + dead `.bib` copies `[DONE]`

**Problem (audit: major).** Every intermediate document hardcodes the basic course's
paths: `\bibliography{basic/bibliography/…}` at
`intermediate/docs/material_apoyo/01_Apuntadores.tex:556`, `03_Memoria-dinamica.tex:448`,
`00_Template.tex:171`, `material-completo-intermedio.tex:147` and
`intermediate/docs/info_curso/2_Bibliografia.tex:49`; `\lstset{inputpath=basic/code/}` at
`00_Template.tex:5` and `material-completo-intermedio.tex:19`; `\graphicspath{…{basic/media/}}`
at `intermediate/docs/info_curso/{1_Lineamientos,2_Bibliografia,3_Proyecto}.tex:4`.
Meanwhile `intermediate/bibliography/*.bib` and `advanced/bibliography/*.bib` are
byte-identical copies read by no build at all. Because `.d` files are generated from
`.fls`, which never records `.bib` inputs (bibtex runs without `-recorder`), make cannot
see bibliography changes for foreign-course paths: editing `basic/bibliography/web.bib`
leaves intermediate PDFs "up to date" with stale citations.

**Owner response.** Erase all `.bib` items (and files) that are not referenced at all in
the intermediate docs. If nothing is left, a `.bib` placeholder is fine (the file must still
exist) — placeholder material belongs in the template anyway. Also wants the plan for
fixing the stale-citation Makefile gap. This point must end up totally fixed in this session.

**Decision.** QUEUED — full fix (content + structural).
**Curation rule (decided 2026-12-06):** strict `\cite`-only, applied to all three courses.
A key survives in a course's `.bib` set iff that course's documents contain `\cite{...}`
with that key (`\nocite{*}` of `2_Bibliografia.tex` does NOT count as a reference; that
sheet shrinks to what the course actually cites and gets re-curated in the content phase).
Expected end state (to be verified by the verification pass):
`basic/main.bib` = dennisritchie, cppreference, cprimerplus · `basic/misc.bib` = rae,
learnRuby · `basic/web.bib` = stackoverflow, octoverse, tiobe, tiobeDefinition,
googleTrends, speedComparison · `intermediate/main.bib` = dennisritchie, cppreference,
cprimerplus, isoC18 · `intermediate/misc.bib` = empty placeholder · `intermediate/web.bib` =
stackoverflow, octoverse, tiobe, memory · `advanced/*.bib` = empty placeholders (no docs).

**Plan.**
1. *Content*: repoint every cross-course reference to its own course (`\bibliography`,
   `\lstset{inputpath}`, `\graphicspath`); then apply the agreed curation rule to the
   `.bib` sets; keep `main/web/misc.bib` as empty placeholders where a set ends up with
   nothing (a missing `.bib` file makes bibtex error).
2. *Structural (the "totally fixed" part)*: extend `compile_doc`'s `.d` generation to
   include every file latexmk actually consumed — `.fls` `INPUT` lines as today **plus**
   the `.bib`/`.bst` inputs recorded in `build/<bname>.fdb_latexmk` (verified present,
   with checksums). After this the dependency graph is complete no matter where a document
   points; `course_deps`' bib entries become belt-and-braces.
3. Optional loud guard (ties into #15): a check that fails when any `\bibliography` /
   `\includegraphics` / `\subfile` / `inputpath` path escapes its own course — this is the
   check that would have caught the current bug.

Placeholder `.bib` files stay empty apart from an explanatory comment line — example
entries belong in `00_Template.tex`, not in the real bibliography files (owner).

### #3 — Makefile: filenames interpolated into shell/make syntax `[DONE]`

**Problem (audit: critical under the hostile-PR threat model).** `Makefile:87`
`AGGREGATORS := $(shell grep -lF '\subfile{' $(SOURCES))` runs at parse time on *every*
invocation and pastes contributor-controlled filenames into a shell command line (CWE-78).
Recipes (`compile_doc`, `Makefile:100-113`) interpolate paths unquoted (CWE-78). Generated
`build/*.d` files are make syntax derived from unsanitized `.fls` paths and are re-parsed
with `-include` (CWE-94). `LATEXMK_FLAGS` (`Makefile:36`) lacks `-norc`, so a contributed
`.latexmkrc` would execute as Perl on `make`. Context: the repo is public (#16).

**Owner response.** Wants the problem simplified with alternatives and a recommended
solution plan; wants to iterate the Makefile so it is even safer than now; must end fixed
in this session.

**Decision.** QUEUED — plan below (alternative B); **approved by owner 2026-12-06** as
part of the Lane A Makefile work package (#3 + #4 + #12).

**Plan (recommended alternative B — restructure + sanitize).**
1. Add `-norc` to `LATEXMK_FLAGS`; quote every interpolation in recipes; validate goal
   stems against `^[A-Za-z0-9._/-]+$` in `src_of`.
2. Remove the parse-time `$(shell grep …)`: discover aggregators inside a recipe with
   `find -print0 | xargs -0`, or maintain the list explicitly.
3. Make `.d` generation safe (allowlist-filter paths before wrapping in `$(wildcard …)`)
   and complete (include `.bib` inputs — same step as #2-structural).
4. Re-run the edge-case test matrix (#12) after each step.

### #4 — `guard-clean` denylist bypass (`make clean-all BUILD=../`) `[DONE]`

**Problem (audit: major).** `Makefile:186-194` blocks `""`, `.`, `..`, `./`, `/`,
`docs*`, `config*`, `basic*`… but not `../`, `..//`, absolute paths, `*`, or
`shared-media` (the `media*` pattern does not match `shared-media`). `clean-all` then runs
unquoted `rm -rf $(BUILD) $(PRODUCTS) $(REPORTS)`: one mistyped override deletes data far
outside the build dirs.

**Owner response.** Likes the fix (invert to an allowlist accepting only
`build|products|reports`, or realpath-verified paths inside the repo, before any `rm -rf`);
but first wants an analysis of whether the space of valid statements could be so huge that
the final solution fails to cover it.

**Decision.** QUEUED — analysis delivered in the review conversation: the valid-statement
space is closed and small (see "Analysis: scope of valid values for BUILD/PRODUCTS/REPORTS"
below); a normalized allowlist covers 100% of it. Implement the allowlist.

**Analysis: scope of valid values for BUILD/PRODUCTS/REPORTS.**
- These three variables only ever name output directories for generated artifacts
  (`Makefile:33-35`); no code path points them at source content.
- They are `:=`-assigned: only a deliberate command-line `make BUILD=…` overrides them
  (environment variables do not, absent `make -e`). The only surface is intentional use.
- Legitimate value space today: the three default names plus cosmetic spelling variants
  (`build/`, `./build`, `build//`, `build/.`). Nothing in the repo, the docs or the hooks
  uses anything else. The space is small and closed precisely because the variables have
  exactly one purpose: naming the repo's generated-output dirs.
- What a strict allowlist excludes: hypothetical custom output dirs (`/tmp/x`, `out/`).
  Acceptable — unused today, and supported later by deliberately extending the allowlist or
  documenting an `OUT_ROOT`. Failing loudly on an unusual override is the right behavior
  (consistent with the loud failure for unknown hook names at `Makefile:62`).
- Implementation must handle: trailing slashes, `./` prefixes, `..` components
  (normalize before comparing), symlinks (compare `realpath` against the repo root's
  canonical path), empty string, and the non-`all` `clean` target (same guard).

### #5 — `info_curso` sheets duplicate + contradict each level `[DROPPED]`

**Problem (audit: major).** `1_Lineamientos` / `2_Bibliografia` / `3_Proyecto` are
byte-identical between `basic/` and `intermediate/` except two lines, yet describe a
10-tema program that contradicts each level's own `0_Temario`, and `3_Proyecto.tex:40`
mandates dynamic memory for the basic level.

**Owner response.** Drop it. This corresponds to the in-progress status of the repository:
we are migrating from an old one, so vestiges naturally remain, and they will be fixed when
the migration stage concludes and content writing actually starts. Currently resolved — no
recording nor immediate fix needed.

**Decision.** DROPPED. Content-phase work.

### #6 — 9 placeholder `\ref{...}` in `06_Complementos.tex` `[DROPPED]`

**Problem (audit: major).** `intermediate/docs/material_apoyo/06_Complementos.tex:160-248`
renders `??` for nine literal `\ref{...}` placeholders — the only warnings in the corpus.
Related: `material-completo-intermedio.tex:139` has that doc's `\subfile` commented out.

**Owner response.** Drop it, similar to #5: the topic is under construction and not
concluded at all — that is exactly why it is not included in the "material completo".
Status fully resolved.

**Decision.** DROPPED. Content-phase work.

### #7 — README + Makefile documentation `[RECORDED]`

**Problem (audit: minor, docs).** `README.md` is two sentences: no prerequisites, no build
instructions, no structure map, no note that `products/` is intentionally unpublished. The
de-facto usage doc is the `Makefile` header, which references a non-existent `full.tex`.
Everything must be compiled from the repo root (root-relative `\subfile`/`\input` paths),
undocumented.

**Owner response.** The README is (maybe) the biggest to-do right now and the owner is
aware of it. To be written with `fractal-scribe`, in Spanish, including: prerequisites,
build instructions, workflow, and instructions to work with and modify the Makefile — with
strong emphasis on the Makefile: an exhaustive explanation of how it works, how it was
built, its important parts, how the hooks system works and how to customize it to a user's
own needs. It must include the structure map, project tree and workflow. The recommended
content will be revisited to approve or deny it. Preference: fix in this session, but if
there are too many items, record it exhaustively and fix in a fresh session.

**Decision.** RECORDED with full spec below; **spec approved 2026-12-06**, execution in a
fresh dedicated session **after** the Makefile items (#2/#3/#4/#12) land, because the
README's core sections document exactly the code this session changes.

**Spec (Spanish README, sections).**
1. Qué es y para quién — keep the existing paragraph verbatim.
2. Edición vigente — 2027-1 (item #17).
3. Requisitos — TeX Live (or MiKTeX) + `latexmk`; package list pointer
   (`config/preamble.tex`).
4. Compilación rápida — `make`, `make <ruta-o-nombre>.tex`, `make all`,
   `make basic|intermediate|advanced`, `make estado`, `make rawlog`, `make clean`,
   `make clean-all`, `MAIN=…`; note that bare `make` builds the template doc.
5. Mapa del repositorio — project tree; `info_curso` vs `material_apoyo`; `config/`,
   `shared-media/`, `bibliography/`, `code/`, `media/`; `advanced/` is empty scaffolding.
6. Salidas de compilación — `build/` / `products/` / `reports/`, the name-mangling scheme;
   `products/` intentionally not published; PDFs go out via GitHub Releases (#18).
7. **El Makefile a fondo** (exhaustive, per owner): how it was built and why — pattern
   rules, `compile_doc`, name mangling (`PSTEM`/`bname`/`rname`/`pstem`), `.d` dependency
   tracking (`.fls` + `.fdb_latexmk`), aggregator detection, goal resolution (`src_of`),
   `guard-clean`; and "cómo modificarlo con seguridad" (adding a course, a target, a hook).
8. **Hooks personales** (exhaustive, per owner): the `local` file, the `HOOKS` registry,
   hook anatomy (`HOOK_DOC` / `HOOK_VIEW` / `HOOK_ONLY`), how to write and register your
   own hook, what the `fractal` hook does generically, `ZATHURA_WIDTH`.
9. Cómo agregar un documento — checklist (conventions from `Notas.txt:46-52`).
10. Licencias y atribución — pointers to `LICENSE`, `NOTICE`, `config/LICENSE`, plus the
    status note of item #1.
11. Nota para colaboradores — 2-person team; the repo is public to replicate, not to
    contribute (item #15).

---

## Session log (2026-12-06) — implementation of the QUEUED items

**Lane A (`fractal-architect`, `Makefile` only)** — items #2-structural, #3, #4, #12,
#13-comment, #8-comments: `-norc` added (`Makefile:59`); parse-time `$(shell grep …)`
removed, aggregators now discovered by `$(wildcard */docs/*/material-completo-*.tex)`
(naming convention — auto-detection preserved); pure-make `^[A-Za-z0-9._/-]+$` validation
for goals, tree names, `MAIN`, hook vars and `BUILD/PRODUCTS/REPORTS`; every recipe
interpolation quoted; `.d` writer allowlist-filters every path before `$(wildcard …)`
wrapping and now merges the `.bib`/`.bst` inputs recorded in `build/<bname>.fdb_latexmk`
(previously **zero** bib entries in any `.d`); `guard-clean` is a `realpath -m` allowlist
of `build|products|reports` for both `clean` and `clean-all`; `bname` folds the section dir
(`build/basic.material_apoyo.00_Template.*`) with a belt-and-braces duplicate check;
`local` value must be one literal registered token; `src_of` accepts only `*/docs/`
sources with an explanatory error. Full edge-case test matrix green (33 rows).

**Lane B (`fractal-slave`, content paths)** — items #2-content, #8-`.tex`, #9, #10:
11 cross-course references repointed to their own course (`\bibliography` ×5,
`\lstset{inputpath}` ×2, `\graphicspath` ×3) + `basic/code/ejemplo-estilos-listing.c`
copied to `intermediate/code/` (per-course self-containment, `Notas.txt:46-52`); `.bib`
sets curated to the strict `\cite`-only end state recorded in item #2 (both-direction
check PASS, all three courses); `full.tex`/`info_general` comment fixes; `config/LICENSE`
scope list corrected to the 9 real files; `intermediate/media/03_memoria_dinámica/` →
`03_memoria-dinamica/` (git mv) with both `\graphicspath` lines updated; zero non-ASCII
names left in the tree.

**Verification pass (general)** — verdict **VERIFIED**: clean rebuild 22/22 documents,
zero errors / zero undefined citations / zero missing files in final logs (the 9 known
`06_Complementos` reference placeholders are the only warnings, item #6 accepted);
dependency graph correct at `.d` and behavioral level; `guard-clean` refuses `../`,
`/tmp`, `shared-media`, `*`, `..` deleting nothing and accepts only the three defaults;
ambiguity and non-document goals rejected with clear messages; `full.tex` zero outside
this record; cite/bib set equality exact per course; `estado` lists both aggregators;
no hook ever fired; `local`, `.gitignore`, `README.md` untouched (`Notas.txt` carries
only the owner's own pre-lane edit).

**Residual risks / nuances (recorded, not blocking).**
- latexmk 4.87 is content-digest based: a `touch`-only change of a `.bib` re-runs the
  make recipe (make-level staleness is fixed) but latexmk itself answers "Nothing to do"
  until the file's *content* changes. Stock latexmk behavior, identical before/after.
- File names containing a *space* split into words before make's checks see them; they
  fail loudly ("No rule to make target") but not at parse time. Any other metacharacter
  is rejected at parse time.
- `.`/`..` components pass the charset regex; the `.d` prefix allowlist
  (`basic|intermediate|advanced|config|shared-media/`) and `$(wildcard)` bound the impact.
- `realpath -m` is GNU coreutils (macOS would need `grealpath`) — same portability family
  as the NFC/NFD concern that motivated item #10.
- `course_deps` is deliberately coarse: any same-course `.bib`/`config`/`media` touch
  rebuilds that course's documents.
- One-time `build/` artifact rename from the `bname` change: done (verification ran
  `make LOCAL= clean-all` then rebuilt).

**Proposals disposition (updated 2026-12-06).**
1. Bare `make` default `MAIN` — DECIDED: keep pointing at `00_Template.tex` (owner).
2. `intermediate/code/ejemplo-estilos-listing.c` byte-identical copy of basic's — DECIDED
   2026-12-27 (owner): leave it in both courses. No action; the duplicate is deliberate
   (per-course self-containment, consistent with item #2's principle).
3. Media-directory naming convention unification — REJECTED (owner: "Don't change my
   names"). Directory names stay exactly as they are; document names were never in scope.
4. `git config user.email` → GitHub noreply for future commits (item #13) — owner's call,
   standing.
5. `.gitignore` posture (#11) — DECIDED 2026-12-27 (owner): TRIM, exactly the disposition
   presented. Implemented and verified the same day (348 → 93 lines, 30/30
   `git check-ignore` checks PASS, pattern set equal to the approved spec in both
   directions).

**Commit state: nothing is committed.** The worktree holds the owner's pre-existing
uncommitted migration batch plus this session's work. Suggested split: (1) `Makefile`
hardening + dependency graph + guard-clean; (2) content repointing + `.bib` curation;
(3) path rename + comment/license fixes; (4) the owner's own migration batch (or fold
as it stands).

---

## Session log (2026-12-27) — closing decisions and item #11

**Owner decisions.** (1) Item #11: full trim of `.gitignore`, exactly as presented —
executed below. (2) Demo code: `intermediate/code/ejemplo-estilos-listing.c` stays in
both courses (the duplicate is deliberate — per-course self-containment). (3) Bare `make`
keeps pointing at `00_Template.tex` (closes the default-`MAIN` proposal). (4) Commit plan
parked until the owner says the work is done.

**Item #11 implementation (fractal-slave, `.gitignore` only).** 348 → 93 lines (−255):
custom rules anchored (`/local`, `/build/`, `/products/`, `/reports/`; `compile-report*`
deleted with its legacy comment); kept — core aux + build-tool set (incl. `*.synctex*`,
`*.fdb_latexmk`, `*.bbl`/`*.bcf`/`*.blg` family, `latex.out/`, `*.idx` family) and the six
loaded-package rules (`*.cut`, `*.brf`, `*.lol`, `*.listing`, `*.dpth`/`*.md5`/`*.auxlock`,
`*.xcp`) plus generic backup/swap junk (`*.bak`, `*.sav`, `*.bak[0-9]*`, `.*.swp`,
`*.backup`, `*~[0-9]*`); deleted — every unloaded-package block including the collision
traps (`*.[1-9]*` ledmac family, feynmf `*.mf`/`*.mp`/`*.tfm`, gnuplot `*.table`,
`*-tags.tex`, `*.el`, `*.ver`, `.texpadtmp`, `*.lyx~`, `*.tps`, `TSWLatexianTemp*`, and the
rest of the ~35 package blocks). `*.pdf` stays commented so `basic/media/presentaciones/`
remains tracked. Verified: `git check-ignore -v` 30/30 PASS (both directions — e.g.
`basic/docs/practica.1`, `basic/docs/sesion.12`, `tema-tags.tex`, `modelo.el`,
`resultados.table`, `basic/media/x.mp`, `basic/local`, `basic/products/x.pdf` all now
NOT-ignored, while `local` at root, `build/x`, `products/x.pdf`, `reports/x.txt` and every
kept aux rule still match); no tracked file newly ignored
(`git ls-files -i -c --exclude-standard` → 0); no previously-ignored junk surfaced in
`git status`. Nothing committed.

**With this, every actionable item of the audit scope (#2, #3, #4, #8, #9, #10, #11, #12,
#13, #14) is implemented and verified.** Remaining: the deferred work (#1 licensing /
MANIFEST, #7 README, #18 Releases + CI) and the commit plan, all parked per the owner.

### #8 — Stale `full.tex` references `[DONE]`

**Problem (audit: minor).** `full.tex` is referenced at `Makefile:84,94,125,130` and
`basic|intermediate/docs/material_apoyo/00_Template.tex:16`; `make full` fails today. Also
`material-completo-intermedio.tex:13` shows a `basic/…` compile path, and
`00_Template.tex:74` says `docs/info_general/` (it is `info_curso`).

**Owner response.** `full.tex` was the probing file for the final implemented "recursos
completos" files; every appearance of `full.tex` must become the basic/intermediate
"recursos completos" file. Must be fixed in this session.

**Decision.** QUEUED. **Naming decided 2026-12-06:** keep `material-completo-{basico,
intermedio}.tex`; only fix the stale references. Split across lanes: the `Makefile` comment
fixes (lines 84, 94, 125, 130) belong to Lane A; the `.tex` comment fixes
(`00_Template.tex:16,74` in both courses, `material-completo-intermedio.tex:13`) to Lane B.

### #9 — `config/LICENSE` scope names non-existent `header-alt` `[DONE]`

**Problem (audit: minor).** `config/LICENSE:24` lists its scope as "(preamble, header,
header-alt, colors, and related configuration macros)"; `header-alt` does not exist in
`config/` (files today: `callout-boxes`, `code-circled-numbers`, `colors`,
`definition-frame`, `header`, `inline-code`, `listing`, `preamble`, `splitpar`).

**Owner response.** Unfamiliar with the `header-alt` mention; the license is the first
version and it is fine to iterate it so it fits the project's needs. Record or fix
in-session — the orchestrator decides based on whether a big conversation is needed.

**Decision.** QUEUED — small factual fix, no big conversation needed: correct the scope
list to the actual files (or make it non-enumerative: "the files under `config/`"). The
license split itself (MIT for the config bundle vs CC BY-NC-SA for content) is coherent
and stays; any deeper license-terms conversation folds into the item #1 licensing session.

### #10 — Non-ASCII path `03_memoria_dinámica/` + naming convention `[DONE — renames rejected]`

**Problem (audit: minor).** `intermediate/media/03_memoria_dinámica/` contains a non-ASCII
`á`, referenced from `intermediate/docs/material_apoyo/03_Memoria-dinamica.tex:4` and
`material-completo-intermedio.tex:18`. Works on Linux UTF-8 (proven via `.fls`), but the
Makefile's `fls`→`grep/sed`→`.d` byte-matching is NFC/NFD-sensitive (macOS checkouts) and
breaks zip transfers. Naming is inconsistent across courses
(`03_Memoria-dinamica.tex` vs `03_memoria_dinámica/`, `02_Lenguaje-C.tex` vs `media/02_C/`).

**Owner response.** Fix it: change any occurrence of accents in the project — not just the
rename, but track whether it could affect anything and make the proper changes. Must be
fixed in this session.

**Decision.** DONE 2026-12-06: the accented directory was renamed to ASCII
`03_memoria-dinamica/` (owner-ordered), both `\graphicspath` lines updated, zero non-ASCII
names remain in the tree, rebuild verified. The follow-up naming-convention unification
proposed by lane B (aligning media dir names with document stems, e.g. `02_C` →
`02_Lenguaje-C`) was REJECTED by the owner 2026-12-06 ("Don't change my names") — directory
names stay exactly as they are. Document names (e.g. `03_Memoria-dinamica.tex`) were never
touched and were never in scope.

### #11 — `.gitignore` depth rules + template rule review `[DONE]`

**Problem (audit: minor).** `local` (line 2) is unanchored and matches a file or directory
named `local` at any depth. The r(e)ledmac template rules (`*.[1-9]`, `*.[1-9][0-9]`, …)
swallow numbered handouts like `practica.1` anywhere in the tree; other exotic rules
(`*.el`, `*.mp`, `*.mf`, `*.table`, `*.ver`, `*.t[1-9]`, …) are plausible collisions for a
C-course repo. `compile-report*` (line 4) is legacy next to `reports/`.

**Owner response.** `compile-report*` is indeed legacy — delete it. Wants an explanation
of the "depth levels" issue (given in the review conversation). The template sections for
unused packages must be walked through carefully together — the owner is very picky about
LaTeX configs. To be fixed in this session, through a lot of conversation in the final
points.

**Decision.** DONE 2026-12-27 — full TRIM (owner: "trim it"), exactly the disposition
presented: custom rules anchored (`/local`, `/build/`, `/products/`, `/reports/`;
`compile-report*` deleted); core aux + build-tool rules kept; rules for the six loaded
packages kept (`*.cut` comment, `*.brf` hyperref, `*.lol` listings, `*.listing` tcolorbox,
`*.dpth`/`*.md5`/`*.auxlock` TikZ/PGF, `*.xcp` xcolor) plus generic backup/swap junk;
every unloaded-package block deleted including the traps (`*.[1-9]*` ledmac, feynmf,
gnuplot `*.table`, `*-tags.tex`, `*.el`, `*.ver`). `.gitignore` 348 → 93 lines.
Verified with `git check-ignore -v` 30/30 (incl. `basic/docs/practica.1`, `basic/local`
and `basic/products/x.pdf` now NOT-ignored — the depth bugs are fixed), no tracked file
newly ignored, no junk newly untracked.

### #12 — Makefile robustness `[DONE]`

**Problem (audit: minor cluster).** `Makefile:50` `bname` collides for same-basename docs
within one course (build/ cross-contamination, wrong `rawlog`/`clean`); `Makefile:58-64`
`local` hook validation uses `$(filter …)` so wildcard/multi-word content passes into shell
text; `Makefile:87` `grep` is comment-blind and hangs make if `SOURCES` is empty;
`Makefile:136` accepts `config/preamble.tex` as a document goal then fails confusingly;
`config/preamble.tex:45` `\thesection` requires `\topicnumber`; default `MAIN` is the
lorem-ipsum template.

**Owner response.** Looks good: anything detectable in the Makefile that can be iterated
should be implemented and tested exhaustively. The `src_of` doc-goal validation should be
fixed with validation tests. The `\topicnumber` behavior is expected and a design decision —
no fix needed.

**Decision.** QUEUED — implement `bname` disambiguation, exact-match `local` validation,
`grep` safety (comment-blindness accepted or documented, stdin hang fixed), `src_of`
restricting document goals to `docs/` sources; exhaustive tests. Excludes `\topicnumber`
(owner: intended). The default-`MAIN` question is folded into the Makefile lane as a
proposed option.

### #13 — Personal-data exposure `[DONE — email is owner's call]`

**Problem (audit: info).** Commit metadata is public: every commit carries
`Oscar-Cabr <oscar.cabrerarojas@gmail.com>` (and `Racso Fractal` with the same address),
rendered by GitHub and harvestable. The shared `Makefile:71-76` records the display
`eDP-1`, exact tiling geometry (996 px tile, 776 px width, 19 px statusbar) and
`$HOME/.config/sh-scripts/…` paths; commit `3a7942a` names `swaync`. `Notas.txt` holds
candid personal notes (judged harmless — no credentials, no student data).

**Owner response.** Wants a deeper and clearer explanation (given in the review
conversation). Does not seem very important but should get fixed in this session.

**Decision.** QUEUED (small): trim the machine-specific comment from the Makefile (move
the geometry rationale to the hook side); optionally adopt the GitHub noreply address for
future commits (owner decision; history is not rewritten — no security value in it).
`Notas.txt` stays untouched.

### #14 — `.gitkeep` sweep `[DONE]`

**Problem (audit: nit).** Leftover `.gitkeep` placeholders next to real content
(`intermediate/docs/info_curso/.gitkeep`, `advanced/bibliography/.gitkeep`).

**Owner response.** Fix the `.gitkeep` files in directories where files already exist.
Everything else in the cosmetic tail (overfull boxes, template placeholder prose, `fpuede`
typo, unused labels, orphan media, etc.) is dropped — the owner is handling it. This point
gets fixed in the next turn.

**Decision.** DONE 2026-12-06 (owner: "clean all the unnecessary .gitkeep"): removed the
placeholders sitting in directories that already hold real content —
`intermediate/docs/info_curso/.gitkeep`, `advanced/bibliography/.gitkeep`,
`intermediate/code/.gitkeep` — and kept the four legitimately empty-dir placeholders under
`advanced/` (`code/`, `media/`, `docs/info_curso/`, `docs/material_apoyo/`). Cosmetic tail
of the audit's item: DROPPED (owner's own backlog).

### #15 — Toolchain naming, CI `[CLOSED / CI pending]`

**Problem (audit: minor / judgment).** No toolchain documentation; CI absent; several
"nice to have" doc artifacts proposed.

**Owner response.** Naming TeX Live + latexmk sounds good (goes into the README). On CI:
"I don't know what you're talking about, but we'll be 2 collaborators." CONTRIBUTING.md /
CHANGELOG.md are not necessary — the repo is public to replicate, not to contribute. Do not
restructure `Notas.txt`. Nothing about English docs. Everything in this item gets handled
in-session.

**Decision.** CLOSED sub-items: no CONTRIBUTING/CHANGELOG; `Notas.txt` untouched; no
English docs. The TeX Live + latexmk line folds into the README (#7). **CI decided
2026-12-06:** yes, but built later together with the #18 GitHub Releases work (the workflow
then also attaches the PDFs to releases) — one integration point instead of two. The spec
is recorded in the "Recorded specs" section below.

### #16 — Repo is public `[CLOSED]`

**Owner response.** The repo is public, with the considerations in #15 (open to replicate,
not to contribute).

**Decision.** CLOSED (fact). Recorded consequences: item #1's exposure is live today
(third-party images are already published); item #3's threat model is relevant even if
external PRs are not the workflow.

### #17 — Current edition is 2027-1 `[CLOSED]`

**Owner response.** The current edition is 2027-1 — the one being prepared and the edition
from which redaction starts. (Git history's "2026-2" is the migration source course.)

**Decision.** CLOSED (fact). The README spec (#7) declares 2027-1.

### #18 — Unpublished PDFs → GitHub Releases `[RECORDED + CLOSED]`

**Problem (audit: open question).** `products/` is gitignored, so GitHub shows sources but
no PDFs; intent undocumented.

**Owner response.** Unpublished PDFs are intentional: the plan is exactly GitHub Releases
for students to get the PDFs. Document it and close this item — implementation comes much
later.

**Decision.** RECORDED + CLOSED. README spec (#7) documents the fact and points to the
future Releases workflow; implementation deferred. Note the synergy with #15's CI question:
the same workflow can build and attach the PDFs to a release.

---

## Decisions taken (2026-12-06)

1. **#2 curation rule + scope** — strict `\cite`-only, all three courses. Decided.
2. **#8 naming** — keep `material-completo-{basico,intermedio}.tex`; fix stale refs only. Decided.
3. **#3/#4/#12 Makefile work package** — approved as proposed (alternative B + allowlist
   `guard-clean` + robustness cluster), run as Lane A. Decided.
4. **#7 README** — spec approved; executed with `fractal-scribe` in a fresh session after
   the Makefile work lands. Decided.
5. **#15 CI** — yes, but built together with the #18 Releases work later; spec recorded
   below. Decided.

**Resolved 2026-12-27:** item #11's `.gitignore` posture — full trim, executed and
verified (see item #11 and the 2026-12-27 session log). Demo-code question resolved the
same day: the copy stays in both courses.

---

## Recorded specs

### CI workflow (items #15 + #18, to be built later)

`.github/workflows/build.yml`, triggered on push and PR: checkout, install TeX Live (full
scheme) + `latexmk`, run `make LOCAL= all` (hooks disabled in CI), fail on any non-zero
exit. Later, for #18: a release job that attaches `products/**/*.pdf` to a GitHub Release
(tag per edition, e.g. `2027-1`). The workflow is also the safe sandbox in which to build
a collaborator's branch (see item #3).

### README spec (#7) — for the dedicated session
