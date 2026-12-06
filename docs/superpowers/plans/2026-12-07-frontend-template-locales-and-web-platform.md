# Frontend Template: Language Rules and Web Platform Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Port the cross-product rules that two production frontends grew since the frontend template was made into `templates/frontend/`: per-language rules (ru, ko, ja), plural and token-spacing rules, font and line-breaking rules, eight DESIGN.md rules and seventeen AGENTS.md rules.

**Architecture:** Rule text only; no code. Two pull requests in series. PR1 touches `LOCALE.md`, `FONTS.md` and the template READMEs' file table. PR2 touches `DESIGN.md`, the template `AGENTS.md`, the template READMEs (file table and Dependencies) and the root READMEs' upstream list. Each PR ships as branch → `tests/run-all.sh` → PR → codex review → fix → squash merge.

**Tech Stack:** Markdown; the repo's checks `tests/run-all.sh` (runs `tests/check_templates.py`: section numbers unique per file, every `FILE.md §N` resolves, no `{{PLACEHOLDER}}`, README zh/en heading parity) and the pre-push denylist hook.

**Spec:** `docs/superpowers/specs/2026-12-07-frontend-template-locales-and-web-platform-design.md`

## Global Constraints

- Template files are English only (`LOCALE.md` §2 of this repo). Template READMEs: Chinese is the source, English is translated from it, both in the same commit, same `##` sections.
- Root READMEs: Chinese `README.zh.md` is the source; `README.md` (English body) and `README.ja.md` from Chinese; `README.de.md` from English; all four in the same commit.
- No product names, private repository names, internal URLs, local absolute paths or personal emails anywhere: template text, spec, plan, commit messages, PR bodies. Sources are named only as "a company site" and "a production web app".
- Blanks are `TODO:` with any example after it ("TODO: the variant, for example ru-BY"). Never `{{...}}`.
- Section numbers are anchors: never renumber, a new section takes the next free number and may sit anywhere. Cross-file references are written `FILE.md §N`, the file named on each one.
- A new rule that overlaps an existing bullet is merged into it; two bullets never say the same thing.
- One open PR at a time. Commits: Conventional Commits, English, ending with the attribution trailer. Run `tests/run-all.sh` before every commit.

## Review Focus

1. **§7 rule 3 contradicting its neighbours.** After the rewrite, `LOCALE.md` §0 item 4 ("plural branches match the source exactly") and the §8 write-back validator row ("plural branches match") still say "match the source". Expected: all three say the branch count follows the target language's registered plural rule. Check in Task 1 Step 4.
2. **New rules stacked on old ones.** DESIGN §7 already says "ambient motion stops and transitions shorten" under reduced motion; DESIGN §9 already fixes 44px touch targets; FONTS §3 already holds the Traditional Chinese HK faces; template AGENTS "Building" already holds barrel imports and the hostname rule. Expected: each new rule merges into or sits beside these without restating them. Check in Tasks 1, 3 and 4 by reading the touched section whole after editing.
3. **A dangling or reused section number.** New sections: `LOCALE.md` §9, `FONTS.md` §6, `DESIGN.md` §10 and §11. Expected: `tests/templates/run.sh` stays green; any `§N` written in the new text resolves.
4. **A source name leaking.** Expected: the pre-push hook passes on the first push of each branch; if it refuses, fix the text and amend, never bypass the hook.
5. **README pairs drifting.** Expected: every changed template README row exists in both zh and en; every root README edit exists in all four languages.

---

## PR1: language rules

Branch: `feat/frontend-template-locales`, off an up-to-date `main`.

### Task 1: `LOCALE.md`: per-language rules, plurals, token spacing, legal address

**Files:**
- Modify: `templates/frontend/LOCALE.md` (§0 item 4, §3, §7 rule 3, §8 write-back row; new §9 at the end of the file, because the ui-copy-gemini draft script sends everything from `## 3.` up to `## 6.` to Gemini by position)

**Interfaces:**
- Produces: `LOCALE.md §9` (per-language rules), cited by nothing yet; `LOCALE.md §7` rule 3 is cited by §9's ru and ko entries.

- [ ] **Step 1: §3 additions.** Beside "CJK punctuation is full-width next to CJK characters." add: a `{token}` that inserts a name or similar word is separated from Han characters and kana by a half-width space (`答应 {name}`, `{name} にキス`), because names are often not CJK; a counter token sits against its number with no space (`1{unit}`). In the bullet "One form of address per language … TODO: which form, and any named exception." append the example: legal body text, for example Terms of Service in the formal form (vous, usted, Sie) while the Privacy Policy follows the product.

- [ ] **Step 2: §7 rule 3 rewrite.** The number of plural branches follows the target language's plural rule as registered in the i18n setup, not the source's. Two ways for a language with more forms than the source: register its plural rule and write every branch (Russian: one / few / many, three branches), or rewrite the line into a form that does not depend on the count (`Photos: {n}`). A language without plurals (ko, ja, zh) writes one branch. Rule 1 ("do not change … keys") is unchanged.

- [ ] **Step 3: new `## 9. Per-language rules`, at the end of the file; §3's "Translated languages" bullet becomes a pointer to it.** Opening paragraph: one subsection per language; each states its variant and `lang` tag, form of address, terms kept in their original script, fixed translations, punctuation and glyph forms, plurals, and script policy where the language has a choice. Then `### ru`, `### ko`, `### ja` with exactly the spec's goal 1 content: ru (variant TODO with ru-RU / ru-BY as examples and place names per the variant's official usage; address TODO, example lowercase вы; Latin-script terms TODO, example AI not ИИ; ё is written; quotes «ёлочки»; three plural forms per §7 rule 3); ko (orthography standard TODO: 한글 맞춤법 or 조선말규범집, which differ on 두음법칙, 사이시옷 and spacing, spacing follows the same standard; hanja TODO: Hangul only, or mixed script limited to a list with the whole-word rule and a test fixture checked per character; Korean standard glyph forms where hanja are written; address and speech level TODO, example 합니다체; no plural, counters carry the number, one branch); ja (kanji first: wasei-kango and native kanji words, kana for characters outside the Jōyō list; technical terms in English, not katakana; katakana only for established loanwords with no common kanji word; です・ます; the word for "you" when a subject cannot be dropped is TODO). End with: fixed translations per language: TODO, one table each.

- [ ] **Step 4: align §0 item 4 and the §8 write-back row with Step 2.** Neither may still say plural branches "match the source".

Run: `grep -n -i 'plural' templates/frontend/LOCALE.md`
Expected: every hit is consistent with "the count follows the target language's registered rule"; no hit says branches match the source.

- [ ] **Step 5: run the checks.**

Run: `tests/run-all.sh`
Expected: exit 0; `templates: … 0 failed`.

### Task 2: `FONTS.md` and the template READMEs' file table

**Files:**
- Modify: `templates/frontend/FONTS.md` (§3; new §6 placed after §4, before §5 Review criteria)
- Modify: `templates/frontend/README.zh.md`, `templates/frontend/README.en.md` (file table rows for `LOCALE.md` and `FONTS.md`)

**Interfaces:**
- Consumes: `LOCALE.md §9` (Task 1) for the README row wording.
- Produces: `FONTS.md §6` (line breaking).

- [ ] **Step 1: §3 additions** after the two Traditional Chinese bullets: a display or serif face that lacks a script the product ships (for example Cyrillic) gets one named fallback face for that script, loaded only for that locale; Korean uses KR-cut faces only and Japanese JP-cut faces only, never another region's Han glyph forms.

- [ ] **Step 2: new `## 6. Line breaking`.** Korean: `word-break: keep-all` on all text, because Korean breaks at spaces. Japanese: `word-break: auto-phrase`, not `keep-all`, because Japanese has no spaces and a whole sentence would not wrap.

- [ ] **Step 3: README rows.** zh first, then en from it. `LOCALE.md` row gains "per-language rules" (zh: 各语言细则); `FONTS.md` row gains "line breaking" (zh: 断行).

- [ ] **Step 4: run the checks.**

Run: `tests/run-all.sh`
Expected: exit 0, including the README heading parity check.

### Task 3: ship PR1

**Files:**
- Add: the spec and this plan (`docs/superpowers/specs/2026-12-07-…-design.md`, `docs/superpowers/plans/2026-12-07-….md`)

- [ ] **Step 1: commit** the template changes as `feat(templates): add per-language rules for ru, ko and ja to the frontend template` (body: what changed and why, sources named only as "a company site" and "a production web app"); commit spec and plan as `docs: spec and plan for the frontend template's language and web platform rules`.
- [ ] **Step 2: push and open the PR.** Expected: the pre-push denylist hook passes.
- [ ] **Step 3: codex review** via the `codex-review` skill, diff inlined, review targets: Review Focus 1–5 above plus "does any ru / ko / ja rule state a product choice as a fixed rule instead of a TODO".
- [ ] **Step 4: fix** the findings worth fixing, rerun `tests/run-all.sh`, push.
- [ ] **Step 5: squash merge** with `gh pr merge --squash`, subject `<title> (#N)`, body describing the final state; switch to `main` and pull.

---

## PR2: visual rules and web platform

Branch: `feat/frontend-template-web-platform`, off `main` after PR1 merged.

### Task 4: `DESIGN.md`

**Files:**
- Modify: `templates/frontend/DESIGN.md` (§2, §4, §6.3 and §6.4, §7; new §10 and §11 placed after §9, before part B)

**Interfaces:**
- Produces: `DESIGN.md §10` (document structure), `DESIGN.md §11` (from approved design to code); Task 5 cites §11.

- [ ] **Step 1: §4 bullets:** easing curves are `--ease-*` tokens, no `cubic-bezier()` literal in components; a CSS recipe used by two components goes into the tokens file, a component's `<style>` holds only its own; `prefers-contrast`, `forced-colors` and `prefers-reduced-transparency` each get one block in the tokens file that changes tokens, and components carry no `contrast-more:` / `forced-colors:` classes; scrollbar colors are declared once.
- [ ] **Step 2: §2 (L3) bullets:** one shared overlay shell, exceptions named; one enter/exit recipe, no component-owned `@keyframes`; a drawn drag handle must drag.
- [ ] **Step 3: §7:** replace "ambient motion stops and transitions shorten" with: movement (translate, scale, rotate, in transitions and animations) is enabled only inside `prefers-reduced-motion: no-preference`; the default is static or a cross-fade; transforms used for static positioning are not motion. Add: entrance motion plays on the first screen only, once.
- [ ] **Step 4: §6.3 + §6.4:** with a `truncate` inline-block on the row, do not switch to `items-baseline` (the clipped box's bottom edge becomes its baseline and drags the row). Fold into criterion 6 rather than adding a new one.
- [ ] **Step 5: new `## 10. Document structure`** (spec goal 6, fifth bullet) and **`## 11. From approved design to code`** (spec goal 6, sixth bullet, naming the frontend-design skill).
- [ ] **Step 6:** `tests/run-all.sh` → exit 0.

### Task 5: template `AGENTS.md` "Frontend"

**Files:**
- Modify: `templates/frontend/AGENTS.md` ("The spec files"; new `### Web platform` and `### Accessibility` after "Building", before "Verifying")

**Interfaces:**
- Consumes: `DESIGN.md §11` (Task 4).

- [ ] **Step 1: "The spec files"** gains the top-down rule from spec goal 7, first bullet.
- [ ] **Step 2: `### Web platform`** with the nine bullets of spec goal 7 in that order; the browser floor names Safari 16.4, Chrome 111, Firefox 128; the IME check is written `e.isComposing || e.keyCode === 229`. Move nothing out of "Building".
- [ ] **Step 3: `### Accessibility`** with the four bullets of spec goal 7.
- [ ] **Step 4:** `tests/run-all.sh` → exit 0.

### Task 6: frontend-design as a dependency; README rows

**Files:**
- Modify: `templates/frontend/README.zh.md`, `templates/frontend/README.en.md` (Dependencies; file table rows for `DESIGN.md` and `AGENTS.md`)
- Modify: `README.zh.md`, `README.md`, `README.ja.md`, `README.de.md` (upstream list, the line after modern-web-guidance)

- [ ] **Step 1: template Dependencies.** "One third-party skill" becomes two. New item: [frontend-design](https://github.com/anthropics/claude-plugins-public/tree/main/plugins/frontend-design), Anthropic's Claude Code plugin; install with `/plugin install frontend-design@claude-plugins-official`; `DESIGN.md` §11 runs it between an approved design and code; other agents copy its `skills/frontend-design/` directory. Keep the modern-web-guidance telemetry paragraph attached to modern-web-guidance.
- [ ] **Step 2: template table rows.** `DESIGN.md` row gains document structure and the design-to-code pass; `AGENTS.md` row's "building and verifying" becomes building, web platform, accessibility and verifying. zh first, en from it.
- [ ] **Step 3: root upstream list.** One line per README after modern-web-guidance: `- [frontend-design](…)：frontend 模板` (zh), `: the frontend template` (en), `：frontend の雛形` (ja), `: das Template frontend` (de).
- [ ] **Step 4:** `tests/run-all.sh` → exit 0.

### Task 7: ship PR2

- [ ] **Step 1: commit** as `feat(templates): add web platform, accessibility and design rules to the frontend template`.
- [ ] **Step 2: push, open the PR.** Expected: the denylist hook passes.
- [ ] **Step 3: codex review**, targets: Review Focus 2, 4, 5, plus "does any rule assume Nuxt or a specific component library (reka-ui) instead of Vue 3.5 + Tailwind 4".
- [ ] **Step 4: fix**, rerun `tests/run-all.sh`, push.
- [ ] **Step 5: squash merge**, switch to `main`, pull.
