# AGENTS.md

## Read in this order

| # | Read | For |
|---|---|---|
| 2 | `DESIGN.md` | Visual constitution: surfaces, tokens, breakpoints, alignment, spacing. Before any style change |
| 3 | `FONTS.md` | Families, weight tiers, sizes. Before changing any of them |
| 4 | `GRID.md` | Container and columns of the public pages. Before changing their layout |
| 5 | `LOCALE.md` | All user-visible copy and the i18n workflow. Before changing copy |
| 6 | `RELEASE.md` | Release notes and version numbers. Before writing a note or changing a version |
| 7 | `WRITER.md` | Who drafts each kind of copy and how to call them. Before writing any user-visible text |

## Frontend

Stack: Vue 3.5 or later and Tailwind CSS 4. TODO: the i18n library, and the commands for dev, test, typecheck, build and end-to-end tests.

### The spec files

- The six files above sit side by side at the repo root, and none repeats another. Token values live only in TODO: the tokens file; the spec files hold the rules.
- Tailwind is configured in CSS: the tokens file declares the tokens with `@theme`, and there is no `tailwind.config.js`.
- Section numbers are anchors, not order. Code comments and other files cite `DESIGN.md §N`; a number is never changed or reused, and a new section takes the next free number.
- A part or section that overrides another names the one it overrides.
- Style changes go top down: change `DESIGN.md` first (families, weights and sizes: `FONTS.md` first), then the code; a component, page or draft never drifts from it on its own. Mockups, design drafts and UI drawn in artifacts follow `DESIGN.md` as well, with recipes copied from the current values in the tokens file, never approximated by eye.

### Building

- Import from the subpath you use, not from a third-party package's barrel entry. Whether a barrel tree-shakes depends on the package (side-effect flags, how it re-exports) and on how you use it; when it does not, the whole barrel ships, including dependencies that may break only in the production build. After upgrading the framework or a dependency, run a real production build and load TODO: the key pages.
- Decide whether you are in production by the runtime hostname, not by build-time environment variables: a preview deployment can be promoted to the production domain with the old values baked in.

### Web platform

- The browser floor is Tailwind 4's: Safari 16.4, Chrome 111, Firefox 128. A feature above the floor is a progressive enhancement: where it is missing, the page falls back to behavior that still works, with no polyfill. Features marked Limited availability are not used by default.
- Subtract before adding: what the platform or the component library already does is not written a second time. An addition first says what the user gets (faster, reachable, readable, safer) and lands in one shared place (a token, a base rule, a shared component, a composable), not at each call site. Each kind of component has one implementation; the overlay shell is `DESIGN.md` §2.
- An overlay has one close function. Esc calls it, and so does the system back gesture where the browser offers one to the page (`CloseWatcher`); the overlay does not push or pop history to close itself. Radio groups, switches and menus use native controls or the project's component library. A widget with no native control (tabs) is one shared component that follows its WAI-ARIA pattern for roles, keyboard and focus. Never a `role` on a `div` standing in for a native control that exists. Interactive elements are never nested.
- A text field that reacts to Enter or Escape on `keydown` first skips IME composition (`e.isComposing || e.keyCode === 229`): that Enter picks a candidate, it does not submit. Where a `<form>` with `@submit.prevent` works, no custom Enter handler is written.
- A closed interactive surface leaves the tab order and the screen-reader tree: unmount it or set `display: none`, and give it `inert` while it is still painted during a closing transition. One that is only `opacity-0 pointer-events-none` stays reachable.
- Text written by users and text from an LLM enter the DOM as text (`{{ }}` or a bound text attribute), never as HTML. Rich text goes through a renderer with raw HTML turned off, and each `v-html` says in a comment what feeds it. A URL from either source is checked to be `http:` or `https:` before it goes into `href` or `src`.
- A heavy dependency used only after a user action is loaded with `import()` at that action. Global plugins and code on public pages never import it statically, or it ships in every visitor's first load.
- Viewport heights use `dvh` (or `svh` where the layout must not resize as the mobile toolbar moves), never `h-screen` or `vh`: mobile toolbars make `vh` taller than the visible area. Breakpoints in hand-written CSS are in rem, matching Tailwind's; scripts read them with `matchMedia()` on the same rem query. px drifts once the user changes the font size.
- Hand-written `:hover`, `:active` and keyframes use the individual `translate`, `scale` and `rotate` properties, never `transform`: two `transform` rules on one element override each other.
- Spacing and alignment that follow reading direction use logical classes (`ms-*`, `me-*`, `ps-*`, `pe-*`, `text-start`); what is pinned to a physical edge (safe-area insets, centering, chat bubbles on their side) keeps physical classes.
- `touch-action: manipulation` on controls comes from one base rule, so fast taps do not zoom; an element that handles its own gestures declares its `touch-action`.
- A cross-origin host that serves a resource the first render needs gets one `preconnect`; other hosts get none. Route code is not prefetched in bulk from the page HTML. Every static file has an explicit `Cache-Control`; `immutable` only for names whose content never changes, and a cache rule's path prefix never matches a page route.

### Accessibility

- Every text control has an accessible name (`<label for>`, a wrapping label or `aria-label`); a placeholder is not one. Fields declare `autocomplete` and `enterkeyhint` by purpose, and identifier fields turn off autocorrect and autocapitalize. A failed submit moves focus to the first invalid field. Validation messages appear on blur or submit, not on the first keystroke.
- A step change moves focus to the new step's heading. A route change reads out the page title through one shared announcer, and every routable page sets a title. Text not in the page's language carries its own `lang`.
- Selected, pressed, current and on/off states of custom widgets carry their ARIA attribute (`aria-selected`, `aria-pressed`, `aria-current`, `aria-checked`); native controls use their own state (`checked`, `selected`). Words that live only in a `title` have not been told to the user: touch screens never show them, so a reason the user must act on is written inline.
- A feature that needs a permission has its own message for a denied permission, saying where to grant it, instead of the generic failure.

### Verifying

- A headless browser asserts behavior and flows. It never takes screenshots to judge looks. Widths, alignment, spacing and breakpoints are worked out from the CSS.
- Looks, layout, art and the tone of copy are judged by a person. Show about three candidates side by side and stop until one is picked; the final version goes back for a yes before it lands in code. Before/after of any mechanical change to art (crop, scale, recolor, re-encode) goes to a person before you continue.
- To tell whether a change broke end-to-end tests that already have failures, run the same specs on the base and on the branch and compare the sets of failing test names, never their counts. Equal counts can hide a new failure behind a flaky test that happened to pass.
- Guard tests that scan the source (raw colors, banned weights, copy gates) have unit tests with samples that try to get past them. A guard that is green only because the repo happens to be clean guards nothing.

## Directory map

| Path | What |
|---|---|
| `DESIGN.md`, `FONTS.md`, `GRID.md`, `LOCALE.md`, `RELEASE.md`, `WRITER.md` | Frontend specs |
| TODO: tokens file | Token values: colors, shadows, radii, weights, font stacks |
| TODO: locale files | Copy, one set per locale |
