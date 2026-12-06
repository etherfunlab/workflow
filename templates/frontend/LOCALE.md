# LOCALE.md — copy and i18n

> The highest authority on every piece of user-visible text (i18n keys, UI literals, error messages) and on the i18n workflow. Read it before changing copy; review ticks §0.
> Rules a machine can check are enforced by tests (§8); the rest by review.
> Who writes each kind of copy, and how to call them: `WRITER.md`.

## 0. Quick checklist (tick each in review)

1. A new key lands in every TODO: required locale in the same PR (§1).
2. One form of address per language, used everywhere but the named exceptions (§3).
3. In CJK copy, a comma or period next to a CJK character is full-width (machine gate).
4. `{token}` and Markdown structure match the source exactly; plural branches follow the target language's plural rule (§7).
5. Neither key names nor copy carry internal meaning: no HTTP status, no backend or vendor names (§2, §4).
6. An error message follows the one pattern and gives a way to recover (§5).
7. TODO: product checks, one line each.

## 1. Locales and sources

TODO: the locales, the default locale and the URL strategy (for example a prefix on every locale except the default).

- **Sources.** TODO: which locales are written by people and which are translated from which source (for example zh → zh-Hant / ja / ko, en → the rest). When two locales are both written by people, they state the same facts; tone and imagery may differ.
- **Fallback is the runtime chain** (TODO: where it is configured). A missing key is shown by the fallback; locale files never hold placeholder values.
- **Parity.** TODO: which locales must have exactly the source's keys on every PR, and which may lag until release (§6).
- TODO: SEO: which pages carry `hreflang` alternates, `x-default` and canonical, and where they are derived from. Derive them from the locale table, never from a hand-kept list.

## 2. Keys and files

- TODO: file layout (for example one JSON file per surface: `i18n/locales/<lang>/<surface>.json`).
- Key names follow `surface.component.element`. TODO: casing per segment.
- Name a key by what the user sees, not by how it is implemented: `error.reply_failed`, not `error.http_500`.
- TODO: syntax traps of your i18n library, and how a broken message fails in development and in a production build; pin that behavior with a test. For example, in vue-i18n message syntax a literal `@` starts a linked message and must be written `{'@'}`; depending on the build setup, a syntax error may only log in development yet blank a component in production.

## 3. Tone

**All languages**

- TODO: rules every language shares (for example no ellipses; an in-progress state is carried by the verb: "Generating photo").

**TODO: each source language**

- TODO: register, sentence or title case, how terse.
- One form of address per language, including serious screens (payment, legal, delete confirmations). TODO: which form, and any named exception (for example the body of the Terms of Service in the formal form, vous, usted or Sie, while the Privacy Policy follows the product).
- CJK punctuation is full-width next to CJK characters.
- A `{token}` that inserts a name or another word is set off from Han characters and kana by a half-width space (`答应 {name}`, `{name} にキス`): names are often not Chinese or Japanese and would run into the text. A token for a counter word (个, 枚) sits against its number with no space (`1{unit}`).

**Translated languages**

- Form of address and every other per-language rule, for source and translated languages alike: §9.

## 4. Glossary

**Never translated:** TODO: brand words, product names, terms kept in their original language.

**Internal terms never reach users** (applies to copy and to new key names):

| Internal | What users see |
|---|---|
| HTTP status, status codes, "server error" | The §5 sentence |
| Backend, upstream, vendor or model names | What the user notices ("The reply didn't arrive"), or no subject at all |
| Internal tier or plan codes | Their display names |
| TODO | |

## 5. Error messages

One pattern; new messages use it and old ones converge on it:

- en: `Couldn't <action>. <recovery>.` (for example `Couldn't load the page. Please try again later.`)
- TODO: the pattern in each other source language.
- The recovery part is dropped only when nothing can be done.
- One thing the user perceives is one sentence: errors that look the same to the user (500 / 502 / 503) share one message.

## 6. Workflow

**During development (new keys with a feature)**

1. TODO: which locales are written in the feature PR. Who writes them: `WRITER.md` §1.
2. Other locales may lag; the fallback chain shows the source meanwhile. Deleting a key deletes it in every locale.
3. Review ticks §0; the machine gates (§8) run with the tests.

**Before release**

- Translate what is missing plus every key whose source changed since the last release.
- Who translates which languages: `WRITER.md` §1. TODO: how languages are grouped so a group shares terminology decisions.
- Translators hand back answers only. A script validates them (§8) and writes them; a batch with one failure is not written and goes back to its translator.
- Before merging: all gates green, plus a read-through of TODO: how many translated files.

**Deleting a key** touches every locale: grep every call site first.

**Adding a language** needs its own spec.

## 7. Hard constraints for translators

Paste these into every translation prompt verbatim.

1. Do not change, add, remove or reorder keys.
2. Keep `{name}`, `{count}` and linked messages (`@:key`) exactly as they are.
3. Plural branches (`|`) follow the target language's plural rule as registered in the i18n setup, not the source's: write each of the target's branches for the counts that select it. A language with more forms than the source either has its rule registered and gets every branch (Russian: one / few / many, three branches), or the line is rewritten in a form that does not depend on the count (`Photos: {n}`). A language without plurals (Chinese, Japanese, Korean) writes one branch. When branches merge or split, every token the source uses still appears in the translation, and none is added.
4. Keep Markdown (`**bold**`, `` `code` ``, `[label](url)`) and HTML structure; translate text nodes only; never translate URLs or email addresses.
5. Keep `\n` and escape sequences where they are.
6. Brand words follow §4.
7. Translate UI idioms (Save, Cancel, Loading) by the target language's UX conventions, not word for word.
8. Translate marketing lines for meaning, not words, and do not expand them: the translation is not noticeably longer than the source.
9. One file at a time; parse the JSON after each.

## 8. Machine gates

| Test | Guards |
|---|---|
| TODO: parity test | Required locales have exactly the source's keys; the rest are subsets |
| TODO: release check (pre-push or CI on the release branch) | Every locale is complete before release |
| TODO: token preservation test | `{token}` and linked messages match the source |
| TODO: copy gates | Banned forms of address, half-width commas next to CJK, ellipses, library syntax traps (§2) |
| TODO: write-back validator | Ownership of each language, keys exist, tokens match the source, plural branches fit the target language's rule, messages compile |

Each gate's check function has a unit test with bypass samples. A gate that only passes because the repo happens to be clean guards nothing.

## 9. Per-language rules

One subsection per language the product ships. Each states its variant and `lang` tag, form of address, the terms kept in their original script, fixed translations, punctuation and glyph forms, plurals, and its script policy where the language has a choice. What is written here applies to every product; each `TODO:` is a product decision.

### ru

- Variant and `lang` tag: TODO (for example ru-RU or ru-BY). Country and place names follow the chosen variant's official usage.
- Form of address: TODO (for example вы, lowercase).
- Terms kept in Latin script: TODO (for example AI, not ИИ).
- ё is written, never replaced by е. Quotation marks are «ёлочки», and „лапки“ inside them.
- Three plural forms (one / few / many): §7 rule 3.

### ko

- Variant and `lang` tag: TODO (for example ko or ko-CN).
- Orthography standard: TODO: for example the South Korean standard (한글 맞춤법) or the standard of Korean in China (조선말규범집, 2016 edition). They differ in the initial-sound rule (두음법칙), the medial ㅅ (사이시옷) and spacing; spacing follows the same standard.
- Hanja: TODO: Hangul only, or mixed script with hanja limited to a list. In mixed script a word is written in hanja only when every character of it is on the list; one character off the list and the whole word is written in Hangul. The list lives in a test fixture, and a test checks every hanja in the copy against it. Written hanja take the Korean standard glyph forms, not the Chinese or Japanese ones.
- Form of address and speech level: TODO (for example 합니다체).
- No plural: one branch (§7 rule 3). Where a count needs a word, a counter carries it (`별 {n}개`).

### ja

- Kanji first: Sino-Japanese words (including wasei-kango) and native words that have kanji are written in kanji; characters outside the Jōyō list are written in kana, except in proper names.
- Technical terms are written under their English names, not transliterated into katakana. Katakana is kept for loanwords that are already established and have no common kanji word.
- Polite form (です・ます).
- When a subject cannot be dropped, the word for "you": TODO.

Fixed translations: TODO, one table per language.
