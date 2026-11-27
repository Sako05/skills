---
name: css-scss-best-practices
description: Self-contained best-practice guide for writing, reviewing and refactoring modern CSS and SCSS (Dart Sass). Use whenever generating, editing, reviewing or debugging stylesheets, design tokens, layouts, themes or component styles. Requires no internet access.
---

# CSS & SCSS Best Practices (offline reference)

This document is complete on its own. Do not try to look anything up online. Follow these rules when you write, review or refactor CSS/SCSS. When rules conflict, the priority order is:

1. **Correctness and accessibility** (it works, it is usable for everyone)
2. **Maintainability** (low specificity, predictable, easy to change)
3. **Performance**
4. **Brevity / cleverness** (last; never at the cost of 1–3)

Knowledge baseline: modern evergreen browsers (Chrome/Edge, Firefox, Safari) as of 2026, and Dart Sass 1.80+. Legacy browsers (IE11) are NOT supported unless the user explicitly says so.

---

## 0. How to respond when asked for CSS/SCSS

- Ask yourself: does the project use plain CSS, SCSS, CSS Modules, Tailwind or CSS-in-JS? Match the existing convention. Do not introduce SCSS into a plain CSS project (or vice versa) without being asked.
- Prefer **native CSS** features (custom properties, nesting, `clamp()`, `color-mix()`, `@layer`, container queries) over Sass features when both solve the problem. Use Sass for things CSS cannot do: compile-time loops, maps, modules, mixins, functions, file splitting without extra HTTP requests.
- Output complete, copy-pasteable code. Comment non-obvious decisions briefly.
- Never invent properties or values. If unsure whether something exists, use the well-known fallback shown in this document.
- When reviewing, list problems ordered by severity and show the fixed code.

---

## 1. Core principles

1. **Keep specificity low and flat.** Prefer single class selectors. Avoid IDs, long descendant chains and `!important`.
2. **Style by class, not by element structure.** `.card__title` not `.card > div h2`.
3. **One responsibility per class** (component, layout, utility, state are separate concerns).
4. **Design tokens first.** Colors, spacing, font sizes, radii, shadows, z-index, durations come from tokens (custom properties / Sass variables), never magic numbers.
5. **Mobile-first, content-first.** Base styles for small screens; enhance with `min-width` queries or container queries.
6. **Let the browser do the layout.** Use flow, flexbox and grid with intrinsic sizing (`min()`, `max()`, `clamp()`, `fr`, `auto-fit`) instead of fixed widths and pixel-perfect hacks.
7. **Don't fight the cascade — organise it** (cascade layers, ITCSS ordering).
8. **Accessible by default:** visible focus, sufficient contrast, respects user preferences (motion, color scheme, font size).
9. **Delete code.** Dead CSS is a cost. Prefer fewer, reusable rules.

---

## 2. Formatting & style conventions

```css
/* Good */
.button {
  display: inline-flex;
  align-items: center;
  gap: var(--space-2);
  padding: var(--space-2) var(--space-4);
  border: 1px solid transparent;
  border-radius: var(--radius-md);
  background-color: var(--color-primary);
  color: var(--color-on-primary);
}

.button:hover,
.button:focus-visible {
  background-color: var(--color-primary-hover);
}
```

Rules:
- 2-space indentation, one declaration per line, one selector per line in lists.
- Space after `:`, semicolon after every declaration (including the last).
- Lowercase, kebab-case for classes and custom properties: `.site-header`, `--color-text-muted`.
- Lowercase hex, short where possible: `#fff`, `#1a2b3c`. Prefer named tokens over raw values.
- No units on zero: `margin: 0;` not `0px`. Exception: inside `calc()` and some functions, keep units (`calc(0px + 1rem)`).
- Leading zero for decimals: `0.5rem` (consistency).
- Use double quotes for strings: `content: "";`, `font-family: "Inter", sans-serif;`.
- Blank line between rule sets.
- Order declarations consistently. Recommended grouping:
  1. Positioning: `position`, `inset`, `top/right/bottom/left`, `z-index`
  2. Display & box model: `display`, `flex*`, `grid*`, `gap`, `place-*`, `align-*`, `justify-*`, `width`, `height`, `margin`, `padding`, `border`, `box-sizing`, `overflow`
  3. Typography: `font*`, `line-height`, `letter-spacing`, `text-*`, `color`
  4. Visual: `background*`, `box-shadow`, `opacity`, `filter`, `outline`
  5. Misc / motion: `transition`, `animation`, `transform`, `cursor`, `will-change`
- Comment *why*, not *what*.

---

## 3. Architecture & file organisation

### 3.1 Layer order (ITCSS-inspired)

From generic/low-specificity to specific/high-specificity:

| Order | Layer | Contents |
|---|---|---|
| 1 | settings | tokens / variables (no CSS output in Sass) |
| 2 | tools | Sass mixins & functions (no CSS output) |
| 3 | reset / generic | box-sizing, reset, normalize |
| 4 | base / elements | bare HTML elements: `body`, `h1`, `a`, `img` |
| 5 | layouts / objects | layout primitives: `.container`, `.stack`, `.cluster`, `.grid` |
| 6 | components | `.button`, `.card`, `.modal` |
| 7 | utilities | single-purpose helpers: `.visually-hidden`, `.u-mt-0` |

### 3.2 Native cascade layers (`@layer`)

Use `@layer` to make the order explicit. Unlayered styles beat all layered styles; later layers beat earlier ones regardless of specificity.

```css
/* Declare order once, at the very top of the entry stylesheet */
@layer reset, base, layout, components, utilities;

@layer reset {
  *, *::before, *::after { box-sizing: border-box; }
}

@layer components {
  .card { padding: var(--space-4); }
}

@layer utilities {
  .u-hidden { display: none; }  /* wins over components without !important */
}
```

Third-party CSS can be wrapped in a low layer:
```css
@import url("vendor.css") layer(vendor);
@layer vendor, reset, base, layout, components, utilities;
```

Note: `!important` inside layers *reverses* layer priority (an important declaration in an earlier layer beats one in a later layer). Another reason to avoid `!important`.

### 3.3 Recommended SCSS folder structure (7-1 variant)

```
scss/
├── abstracts/        # no CSS output
│   ├── _tokens.scss
│   ├── _functions.scss
│   ├── _mixins.scss
│   └── _index.scss   # @forward everything above
├── base/
│   ├── _reset.scss
│   ├── _typography.scss
│   └── _index.scss
├── layout/
│   ├── _container.scss
│   ├── _stack.scss
│   └── _index.scss
├── components/
│   ├── _button.scss
│   ├── _card.scss
│   └── _index.scss
├── utilities/
│   ├── _visually-hidden.scss
│   └── _index.scss
├── themes/
│   └── _dark.scss
└── main.scss         # entry point, only @use statements
```

- Partials start with `_` and are never compiled alone.
- One component per file. File name = block name (`_card.scss` → `.card`).
- `main.scss` contains only `@use` lines (and the `@layer` order statement if used).

```scss
// main.scss
@layer reset, base, layout, components, utilities;

@use "base";
@use "layout";
@use "components";
@use "utilities";
```

For component-scoped setups (CSS Modules, Vue/Svelte scoped styles, Angular), skip the global folder tree; keep tokens global and styles colocated with components.

---

## 4. Naming: BEM

**Block__Element--Modifier**

```html
<article class="card card--featured">
  <img class="card__media" src="..." alt="...">
  <h2 class="card__title">Title</h2>
  <p class="card__body">Text</p>
  <a class="card__link button button--small" href="#">Read</a>
</article>
```

```css
.card { }
.card--featured { }
.card__media { }
.card__title { }
.card__body { }
```

Rules:
- Elements belong to the block, never to another element: `.card__title`, NOT `.card__header__title`.
- Modifiers never stand alone: `class="card card--featured"`, not just `card--featured`.
- A nested component is its own block; combine via "mix": `class="card__link button"`.
- State classes use a prefix and are always combined with a block: `.is-open`, `.is-active`, `.has-error`. Prefer ARIA/native state where available:
  ```css
  .accordion__panel[hidden] { display: none; }
  .tab[aria-selected="true"] { border-color: currentColor; }
  .button:disabled, .button[aria-disabled="true"] { opacity: 0.5; cursor: not-allowed; }
  ```
- Optional prefixes: `l-` layout, `u-` utility, `js-` JavaScript hooks (**never style `js-` classes**), `t-` theme.

---

## 5. Specificity & selectors

Specificity (a, b, c): IDs, classes/attributes/pseudo-classes, elements/pseudo-elements.

- Target: **(0,1,0)** for most rules; max **(0,2,0)** or (0,2,1) for states/contexts.
- Never style with IDs. If you must target an ID: `[id="main"]` gives class specificity.
- Do not qualify classes with elements: `.button` not `a.button`.
- Avoid descendant selectors deeper than 2 levels.
- Avoid the universal selector in hot paths except for resets.

### `:where()` and `:is()`

- `:where()` has **zero** specificity → ideal for resets and defaults that should be easy to override.
- `:is()` takes the specificity of its **most specific** argument.

```css
/* Easy to override defaults */
:where(ul, ol)[role="list"] { list-style: none; padding: 0; }
:where(h1, h2, h3, h4) { line-height: 1.2; text-wrap: balance; }

/* Shorter selector lists */
.article :is(h2, h3):hover { text-decoration: underline; }
```

### `:has()` — the parent/relational selector

```css
/* Card with an image gets a different layout */
.card:has(.card__media) { grid-template-rows: auto 1fr; }

/* Form field with an invalid input */
.field:has(input:user-invalid) .field__label { color: var(--color-danger); }

/* Prevent scrolling when a modal is open */
body:has(dialog[open]) { overflow: hidden; }
```

Keep `:has()` arguments simple and scoped (avoid `body:has(*:hover)`-style selectors; they are expensive).

### `!important`

Only allowed for:
1. Utility classes that must always win (`.u-hidden { display: none !important; }`) — or better, put utilities in the last `@layer`.
2. Overriding third-party inline styles you cannot change.
3. Accessibility overrides such as reduced motion.

Never use `!important` to "fix" a specificity war — fix the selectors.

### Useful pseudo-classes

- `:focus-visible` for focus rings (keyboard), not `:focus`.
- `:user-invalid` / `:user-valid` instead of `:invalid` (only after user interaction).
- `:not()` accepts selector lists: `.list > li:not(:last-child, .is-hidden)`.
- `:empty`, `:first-child`, `:nth-child(2n of .item)`.

---

## 6. Design tokens with custom properties

### 6.1 Token tiers

1. **Primitive tokens** (raw palette): `--blue-600: oklch(0.55 0.2 260);`
2. **Semantic tokens** (meaning): `--color-primary: var(--blue-600);`
3. **Component tokens** (optional, local): `--button-bg: var(--color-primary);`

Components should only consume semantic or component tokens, never primitives directly.

```css
:root {
  /* Primitives */
  --gray-50: oklch(0.98 0 0);
  --gray-900: oklch(0.2 0 0);
  --blue-500: oklch(0.62 0.19 260);
  --blue-600: oklch(0.55 0.2 260);
  --red-600: oklch(0.55 0.22 27);

  /* Semantic */
  --color-bg: var(--gray-50);
  --color-surface: #fff;
  --color-text: var(--gray-900);
  --color-text-muted: oklch(0.45 0 0);
  --color-primary: var(--blue-600);
  --color-primary-hover: var(--blue-500);
  --color-on-primary: #fff;
  --color-danger: var(--red-600);
  --color-border: oklch(0.88 0 0);
  --color-focus: var(--blue-500);

  /* Spacing scale (4px base, in rem) */
  --space-1: 0.25rem;
  --space-2: 0.5rem;
  --space-3: 0.75rem;
  --space-4: 1rem;
  --space-6: 1.5rem;
  --space-8: 2rem;
  --space-12: 3rem;
  --space-16: 4rem;

  /* Typography */
  --font-sans: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif;
  --font-mono: ui-monospace, "SF Mono", Menlo, Consolas, monospace;
  --text-sm: clamp(0.875rem, 0.85rem + 0.1vw, 0.9375rem);
  --text-base: clamp(1rem, 0.95rem + 0.25vw, 1.125rem);
  --text-lg: clamp(1.125rem, 1rem + 0.6vw, 1.5rem);
  --text-xl: clamp(1.5rem, 1.2rem + 1.5vw, 2.25rem);
  --text-2xl: clamp(2rem, 1.5rem + 2.5vw, 3.5rem);
  --leading-tight: 1.2;
  --leading-normal: 1.5;

  /* Radii, shadows */
  --radius-sm: 0.25rem;
  --radius-md: 0.5rem;
  --radius-lg: 1rem;
  --radius-full: 9999px;
  --shadow-sm: 0 1px 2px oklch(0 0 0 / 0.08);
  --shadow-md: 0 4px 12px oklch(0 0 0 / 0.12);

  /* Motion */
  --duration-fast: 120ms;
  --duration-base: 200ms;
  --duration-slow: 400ms;
  --ease-out: cubic-bezier(0.2, 0, 0, 1);

  /* Z-index scale (never use arbitrary numbers) */
  --z-dropdown: 100;
  --z-sticky: 200;
  --z-overlay: 300;
  --z-modal: 400;
  --z-toast: 500;
  --z-tooltip: 600;
}
```

### 6.2 Custom property rules

- Always provide a fallback when a property may be undefined: `color: var(--card-color, var(--color-text));`.
- Use custom properties for anything that changes at **runtime** (themes, states, per-instance overrides). Use Sass variables for **compile-time** constants (breakpoints in media queries, loop config).
- Media queries **cannot** use custom properties (`@media (min-width: var(--bp))` does NOT work). Use Sass variables or literal values there.
- Component API pattern — expose knobs as local custom properties:
  ```css
  .button {
    --_bg: var(--button-bg, var(--color-primary));
    --_fg: var(--button-fg, var(--color-on-primary));
    background: var(--_bg);
    color: var(--_fg);
  }
  .button--danger { --button-bg: var(--color-danger); }
  /* usage: <button class="button" style="--button-bg: hotpink"> */
  ```
  (`--_name` = private by convention.)
- Typed properties with `@property` enable animation of custom properties and give a safe initial value:
  ```css
  @property --angle {
    syntax: "<angle>";
    inherits: false;
    initial-value: 0deg;
  }
  .spinner { animation: spin 1s linear infinite; background: conic-gradient(from var(--angle), red, blue); }
  @keyframes spin { to { --angle: 360deg; } }
  ```

---

## 7. Modern reset (use as the base layer)

```css
@layer reset {
  *, *::before, *::after { box-sizing: border-box; }

  * { margin: 0; }

  html {
    -webkit-text-size-adjust: none;
    text-size-adjust: none;
    color-scheme: light dark;
  }

  @media (prefers-reduced-motion: no-preference) {
    html { interpolate-size: allow-keywords; scroll-behavior: smooth; }
  }

  body {
    min-height: 100svh;
    line-height: var(--leading-normal, 1.5);
    font-family: var(--font-sans, system-ui, sans-serif);
    -webkit-font-smoothing: antialiased;
  }

  img, picture, video, canvas, svg {
    display: block;
    max-width: 100%;
  }

  img, video { height: auto; }

  input, button, textarea, select { font: inherit; color: inherit; }

  button { cursor: pointer; }

  p, h1, h2, h3, h4, h5, h6 { overflow-wrap: break-word; }
  p { text-wrap: pretty; }
  h1, h2, h3, h4, h5, h6 { text-wrap: balance; }

  :target { scroll-margin-block: 5ex; }

  [hidden] { display: none !important; }
}
```

Notes: `interpolate-size` is progressive enhancement (allows animating to `height: auto`); unsupported browsers just ignore it.

---

## 8. Units

| Use | Unit |
|---|---|
| Font sizes | `rem` (respects user settings); fluid with `clamp(rem, rem + vw, rem)` |
| Spacing | `rem` tokens; `em` when spacing should scale with the component's own font size (buttons, badges) |
| Borders, hairlines | `px` (1px is fine) |
| Line-height | unitless (`1.5`) — never `px` |
| Layout widths | `%`, `fr`, `ch` (for text measure, e.g. `max-width: 65ch`), `min()`, `max()` |
| Full viewport height | `100dvh` (dynamic), `100svh` (small), `100lvh` (large) — **not** `100vh` on mobile |
| Container-relative | `cqi`, `cqb` inside container queries |
| Media query breakpoints | `em` or `rem` (e.g. `48em`) — or `px`, but be consistent |
| Durations | `ms` |

- Never use `px` for font sizes (breaks browser zoom/text scaling preferences).
- Fluid type must include `rem` in the middle term so zoom still works: `clamp(1rem, 0.9rem + 0.5vw, 1.25rem)` ✅, `clamp(1rem, 2vw, 2rem)` ⚠️ (vw-only middle can fail WCAG resize).

---

## 9. Layout

### 9.1 Choose the right tool

- **Normal flow** for documents/text.
- **Flexbox** for one-dimensional alignment (rows OR columns, content-sized items: navbars, button groups, media objects).
- **Grid** for two-dimensional layout, or whenever you want items aligned in both axes / defined tracks.
- **Positioning** only for overlays, badges, sticky headers — not for general layout.
- **Never** use floats for layout (only for wrapping text around images). Never use tables for layout.

### 9.2 Layout primitives (reusable)

```css
/* Centered container with fluid gutters */
.container {
  width: min(100% - 2 * var(--space-4), 72rem);
  margin-inline: auto;
}

/* Vertical rhythm: space between siblings */
.stack > * + * { margin-block-start: var(--stack-space, var(--space-4)); }
/* or with flex: */
.stack-flex { display: flex; flex-direction: column; gap: var(--stack-space, var(--space-4)); }

/* Horizontal wrapping group */
.cluster {
  display: flex;
  flex-wrap: wrap;
  gap: var(--cluster-space, var(--space-3));
  align-items: center;
}

/* Responsive grid without media queries */
.auto-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, var(--min-col, 16rem)), 1fr));
  gap: var(--space-6);
}

/* Sidebar that collapses when too narrow */
.with-sidebar {
  display: flex;
  flex-wrap: wrap;
  gap: var(--space-6);
}
.with-sidebar > :first-child { flex-basis: 16rem; flex-grow: 1; }
.with-sidebar > :last-child  { flex-basis: 0; flex-grow: 999; min-inline-size: 60%; }

/* Center anything */
.center { display: grid; place-items: center; }

/* Full-bleed inside a constrained layout */
.content-grid {
  --gutter: var(--space-4);
  --content: 65ch;
  display: grid;
  grid-template-columns:
    [full-start] minmax(var(--gutter), 1fr)
    [content-start] min(var(--content), 100% - 2 * var(--gutter)) [content-end]
    minmax(var(--gutter), 1fr) [full-end];
}
.content-grid > * { grid-column: content; }
.content-grid > .full-bleed { grid-column: full; }
```

### 9.3 Layout rules

- Use `gap` for spacing between flex/grid children, not margins on children.
- Components should not set their own outer margin; the parent/layout controls spacing between components.
- Avoid fixed heights on content containers; use `min-height` / `min-block-size` if needed.
- Prevent flex/grid overflow: `min-width: 0` on flex children that contain long text or code; `minmax(0, 1fr)` instead of `1fr` when content may overflow.
- Use `aspect-ratio: 16 / 9;` instead of padding-hack for media boxes. Pair with `object-fit: cover;` for images.
- Use `subgrid` to align nested items (e.g. card titles/footers across a row):
  ```css
  .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(16rem, 1fr)); gap: var(--space-6); }
  .card { display: grid; grid-row: span 3; grid-template-rows: subgrid; }
  ```
- Sticky: `position: sticky; top: 0;` requires no `overflow: hidden` on ancestors (use `overflow: clip` if you need clipping without breaking sticky).

### 9.4 Logical properties (internationalisation)

Prefer logical over physical so RTL and vertical writing modes work:

| Physical | Logical |
|---|---|
| `margin-left/right` | `margin-inline-start/end`, `margin-inline` |
| `margin-top/bottom` | `margin-block-start/end`, `margin-block` |
| `padding-left` | `padding-inline-start` |
| `width` / `height` | `inline-size` / `block-size` |
| `top/right/bottom/left` | `inset-block-start`, `inset-inline-end`, `inset` |
| `text-align: left` | `text-align: start` |
| `border-left` | `border-inline-start` |

Physical properties are still fine for things that are truly physical (e.g. a shadow direction, a drop-down arrow position that must not flip).

---

## 10. Responsive design

### 10.1 Media queries — mobile-first

```css
.nav { display: flex; flex-direction: column; }

@media (width >= 48em) {   /* range syntax, modern browsers */
  .nav { flex-direction: row; }
}
```

- Prefer `min-width` (or `width >=`) queries; avoid mixing min and max in the same codebase.
- Breakpoints should come from content ("where does it break?"), but keep a small shared scale, e.g.:
  `sm 36em (576px)`, `md 48em (768px)`, `lg 64em (1024px)`, `xl 80em (1280px)`.
- Group media queries with the component they affect (nest them in SCSS / native nesting), not in a giant "responsive.css".
- Use feature queries for preferences and capabilities:
  ```css
  @media (hover: hover) and (pointer: fine) { .card:hover { transform: translateY(-2px); } }
  @media (prefers-reduced-motion: reduce) { /* see §13 */ }
  @media (prefers-color-scheme: dark) { /* see §12 */ }
  @media (prefers-contrast: more) { :root { --color-border: currentColor; } }
  @media (forced-colors: active) { .button { border: 1px solid ButtonText; } }
  @media print { .site-nav, .ad { display: none; } }
  ```

### 10.2 Container queries — for components

Components should respond to their **container**, not the viewport.

```css
.card-wrapper {
  container-type: inline-size;
  container-name: card;          /* optional */
}

.card { display: grid; gap: var(--space-3); }

@container card (inline-size >= 30rem) {
  .card { grid-template-columns: 10rem 1fr; }
}

/* container units */
.card__title { font-size: clamp(1rem, 4cqi, 1.5rem); }
```

Rules:
- `container-type: inline-size` on the parent, never on the element you query from.
- `container-type: size` requires explicit height — rarely what you want.
- Shorthand: `container: card / inline-size;`.

### 10.3 Responsive images

```html
<img src="photo-800.jpg"
     srcset="photo-400.jpg 400w, photo-800.jpg 800w, photo-1600.jpg 1600w"
     sizes="(width >= 64em) 50vw, 100vw"
     width="800" height="600"
     alt="Description" loading="lazy" decoding="async">
```

Always set `width`/`height` attributes (prevents layout shift); CSS `height: auto` keeps it responsive.

---

## 11. Color

- Prefer `oklch()` for new palettes: perceptually uniform, easy to make consistent shades (change L only), wide gamut. Hex/`rgb()`/`hsl()` remain fine.
- Modern space-separated syntax with slash alpha: `rgb(0 0 0 / 0.5)`, `oklch(0.6 0.15 250 / 0.8)`.
- Derive variants with `color-mix()` instead of hard-coding:
  ```css
  --color-primary-hover: color-mix(in oklch, var(--color-primary), black 15%);
  --color-primary-subtle: color-mix(in oklch, var(--color-primary) 12%, transparent);
  ```
- Relative color syntax (progressive enhancement): `oklch(from var(--color-primary) calc(l + 0.1) c h)`.
- Use `currentColor` for icons, borders and SVG fills that should follow text color.
- Contrast (WCAG 2.x AA): **4.5:1** for normal text, **3:1** for large text (≥ 24px, or ≥ 18.66px bold) and for UI components/focus indicators. Never rely on color alone to convey meaning (add icon/text/underline).
- Don't use pure `#000` on pure `#fff` for large body text areas if the design allows softer (e.g. `oklch(0.2 0 0)`); still meet contrast.

---

## 12. Theming & dark mode

```css
:root {
  color-scheme: light dark;
  --color-bg: oklch(0.98 0 0);
  --color-text: oklch(0.2 0 0);
  --color-surface: #fff;
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    --color-bg: oklch(0.17 0 0);
    --color-text: oklch(0.93 0 0);
    --color-surface: oklch(0.22 0 0);
  }
}

/* Manual override via attribute set by JS */
[data-theme="dark"] {
  color-scheme: dark;
  --color-bg: oklch(0.17 0 0);
  --color-text: oklch(0.93 0 0);
  --color-surface: oklch(0.22 0 0);
}
[data-theme="light"] { color-scheme: light; }
```

Alternative compact syntax: `light-dark()` (requires `color-scheme` set):
```css
:root { color-scheme: light dark; }
body { background: light-dark(#fafafa, #1a1a1a); color: light-dark(#222, #eee); }
```

Rules:
- Theme by swapping **semantic tokens only**; components never contain theme conditionals.
- Set `color-scheme` so native controls/scrollbars match.
- In dark mode, reduce saturation of large colored areas and use elevation by lighter surfaces rather than heavy shadows.
- Avoid flash of wrong theme: set `data-theme` in an inline script in `<head>` before CSS paints.

---

## 13. Accessibility

```css
/* Visible focus for keyboard users — never remove without replacement */
:focus-visible {
  outline: 2px solid var(--color-focus);
  outline-offset: 2px;
}
/* NEVER: *:focus { outline: none; } */

/* Screen-reader-only content */
.visually-hidden:not(:focus):not(:active) {
  position: absolute;
  width: 1px;
  height: 1px;
  margin: -1px;
  padding: 0;
  overflow: hidden;
  clip-path: inset(50%);
  white-space: nowrap;
  border: 0;
}

/* Respect reduced motion */
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
    scroll-behavior: auto !important;
  }
}

/* Skip link */
.skip-link {
  position: absolute;
  inset-inline-start: var(--space-2);
  inset-block-start: var(--space-2);
  translate: 0 -200%;
}
.skip-link:focus { translate: 0 0; }
```

Checklist:
- Touch/click targets at least **24×24 CSS px** (WCAG 2.2 AA), ideally **44×44**.
- Do not hide content with `display: none` if it must be read by screen readers; use `.visually-hidden`.
- `display: contents` can remove semantics from some elements in some browsers — avoid on buttons, lists, tables.
- Do not reorder content visually (`order`, `grid` placement, `flex-direction: row-reverse`) so that it contradicts DOM/tab order.
- Content must reflow at 320 CSS px wide and at 200% text zoom without horizontal scrolling (except tables/code/maps).
- Support `forced-colors: active` (Windows High Contrast): don't rely on `background-image`/`box-shadow` for essential borders; use `outline`/`border` with transparent color so they appear in forced colors.
- Links in body text should be distinguishable without color (underline). Use `text-underline-offset: 0.2em;`.
- Use `cursor: pointer` on clickable non-link elements only if they are real buttons.

---

## 14. Typography

```css
body {
  font-family: var(--font-sans);
  font-size: var(--text-base);
  line-height: var(--leading-normal);
  color: var(--color-text);
}

.prose { max-width: 65ch; }
.prose > * + * { margin-block-start: 1em; }

h1 { font-size: var(--text-2xl); line-height: var(--leading-tight); }

code, pre, kbd { font-family: var(--font-mono); font-size: 0.9em; }

pre { overflow-x: auto; tab-size: 2; }

.truncate {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.line-clamp-3 {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 3;
  line-clamp: 3;
  overflow: hidden;
}

.tabular { font-variant-numeric: tabular-nums; }  /* tables, prices, timers */
```

Web fonts:
```css
@font-face {
  font-family: "Inter";
  src: url("/fonts/inter-var.woff2") format("woff2");
  font-weight: 100 900;          /* variable font range */
  font-style: normal;
  font-display: swap;            /* avoid invisible text */
}
```
- Use WOFF2 only, subset fonts, self-host, preload only the 1–2 most critical files.
- Prefer variable fonts over many static weights.
- Use a matching fallback stack; optionally tune with `size-adjust`, `ascent-override` to reduce layout shift.

---

## 15. Native CSS nesting

Supported in all modern browsers. Rules:

```css
.card {
  padding: var(--space-4);

  & .card__title { font-size: var(--text-lg); }  /* descendant */
  &:hover { box-shadow: var(--shadow-md); }       /* pseudo-class — & required */
  &.is-active { outline: 2px solid; }             /* compound */
  .theme-dark & { background: #222; }             /* context: parent selector after */

  @media (width >= 48em) {
    padding: var(--space-6);
  }
}
```

- Native nesting **cannot** concatenate strings: `&__title` does NOT work in plain CSS (it does in Sass). In plain CSS write `.card__title` as its own rule.
- Max nesting depth: 3 levels (same as Sass).
- Nested selectors behave like `:is()` (specificity of the most specific in the list).

---

## 16. Motion & animation

```css
.button {
  transition:
    background-color var(--duration-fast) var(--ease-out),
    transform var(--duration-fast) var(--ease-out);
}
/* NEVER: transition: all ...; (animates unintended props, costly) */

.fade-in {
  animation: fade-in var(--duration-base) var(--ease-out) both;
}

@keyframes fade-in {
  from { opacity: 0; translate: 0 0.5rem; }
  to   { opacity: 1; translate: 0 0; }
}
```

- Animate only `transform` (`translate`, `scale`, `rotate`), `opacity`, and `filter` for 60fps; avoid animating `width`, `height`, `top`, `left`, `margin`, `box-shadow` on large elements.
- Individual transform properties (`translate`, `rotate`, `scale`) are composable and easier to override than a single `transform`.
- Use `will-change` sparingly and only right before an animation; never globally.
- Wrap decorative/large motion in `@media (prefers-reduced-motion: no-preference) { ... }`.
- Entry animations for elements going from `display: none`: `@starting-style` + `transition-behavior: allow-discrete` (progressive enhancement):
  ```css
  .popover {
    transition: opacity 200ms, display 200ms allow-discrete, overlay 200ms allow-discrete;
    opacity: 1;
    @starting-style { opacity: 0; }
  }
  .popover:not(:popover-open) { opacity: 0; }
  ```
- Keyframe names in kebab-case, scoped by component: `card-slide-in`.

---

## 17. Performance

- Ship less CSS: remove unused selectors, avoid duplicating utilities and components.
- Inline critical above-the-fold CSS for large sites; load the rest normally. Do not use CSS `@import` in production plain CSS (blocks parallel downloads) — bundle instead. (Sass `@use` is compiled away, so it's fine.)
- `content-visibility: auto; contain-intrinsic-size: auto 500px;` on long off-screen sections speeds rendering.
- `contain: layout paint;` (or `contain: content`) on isolated widgets.
- Avoid expensive selectors on large DOMs (`*:has()` in broad scopes, very long attribute substring selectors).
- Avoid large `box-shadow`/`filter: blur()`/`backdrop-filter` on many or scrolling elements.
- Prevent layout shift (CLS): dimensions on media, `aspect-ratio`, reserve space for ads/embeds, `font-display: swap` plus metric-adjusted fallbacks.
- Minify and compress (gzip/brotli) in production; keep source maps for debugging.
- In Sass, watch output size: `@extend` and deep loops can explode selector counts.

---

## 18. Forms & interactive elements

```css
.input {
  inline-size: 100%;
  padding: var(--space-2) var(--space-3);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-sm);
  background: var(--color-surface);
}
.input:focus-visible { outline: 2px solid var(--color-focus); outline-offset: 1px; }
.input:user-invalid { border-color: var(--color-danger); }
.input::placeholder { color: var(--color-text-muted); opacity: 1; }

/* Native control theming */
:root { accent-color: var(--color-primary); }

/* Auto-growing textarea (progressive enhancement) */
textarea { field-sizing: content; min-block-size: 3lh; }

/* Don't let iOS zoom: inputs must be >= 16px */
input, select, textarea { font-size: max(1rem, 16px); }
```

- Never remove native semantics for styling; style the native element (`<button>`, `<input type="checkbox">`, `<dialog>`, `<details>`) instead of rebuilding with `<div>`.
- Use `appearance: none;` only when you fully restyle a control and keep it accessible (focus, checked, disabled states).
- `<dialog>` backdrop: `dialog::backdrop { background: oklch(0 0 0 / 0.5); }`.

---

## 19. Common anti-patterns (and fixes)

| ❌ Anti-pattern | ✅ Fix |
|---|---|
| `#header .nav ul li a { }` | `.nav__link { }` |
| `!important` to win specificity | lower specificity / `@layer` |
| `outline: none` on focus | custom `:focus-visible` style |
| Magic numbers `margin-top: 37px` | tokens `var(--space-8)` |
| `z-index: 99999` | z-index scale tokens |
| `height: 100vh` on mobile | `min-height: 100dvh` |
| `transition: all` | list specific properties |
| `font-size: 14px` | `font-size: 0.875rem` |
| `line-height: 24px` | `line-height: 1.5` |
| Floats for layout | flex / grid |
| Fixed widths `width: 960px` | `max-width` / `min()` / `clamp()` |
| Margins on components for spacing between them | `gap` or `.stack` on parent |
| `position: absolute` for layout | grid / flex |
| Styling `.js-*` hooks | separate style classes |
| Vendor prefixes by hand | Autoprefixer with browserslist |
| `div` buttons | `<button>` |
| `display:none` for SR-only text | `.visually-hidden` |
| Color-only error state | color + icon + text |
| Overly generic class `.title`, `.red` | semantic/namespaced `.card__title`, `.text-danger` |
| Deep SCSS nesting (4+ levels) | flatten to BEM |

---

# SCSS (Dart Sass) best practices

Assume **Dart Sass** (the `sass` npm package, or `sass-embedded`). **LibSass / node-sass and Ruby Sass are dead** — never recommend them. Use `.scss` syntax (not indented `.sass`) unless the project already uses `.sass`.

## 20. Module system: `@use` and `@forward` (NOT `@import`)

`@import` is **deprecated** (since Dart Sass 1.80) and will be removed in Dart Sass 3.0. Always use `@use`/`@forward`.

```scss
// abstracts/_tokens.scss
$breakpoints: (
  "sm": 36em,
  "md": 48em,
  "lg": 64em,
  "xl": 80em,
) !default;

$space-unit: 0.25rem !default;
$radius-md: 0.5rem !default;
```

```scss
// abstracts/_index.scss  — re-export a public API
@forward "tokens";
@forward "functions";
@forward "mixins";
```

```scss
// components/_card.scss
@use "../abstracts" as *;        // or: @use "../abstracts" as a;  then a.$radius-md

.card {
  border-radius: $radius-md;
}
```

Key rules:
- `@use` must come **before** any other rules (except `@forward` and variable declarations used to configure).
- Each module is loaded **once** and members are **namespaced** by the file name: `@use "tokens";` → `tokens.$radius-md`.
- `as *` removes the namespace — only use it for your own abstracts index, never for multiple libraries (name collisions).
- `as x` gives a short alias: `@use "sass:math" as m;` (usually keep default `math`).
- Private members start with `-` or `_` and are not exported: `$-internal: 2;`, `@function -helper()`.
- Use `@forward "x" show $a, mixin-b;` / `hide` to control the public API, and `@forward "x" as btn-*;` to prefix.
- `@use` does not output CSS twice even if used in many files — **but** a module that emits CSS will emit it once wherever it's first used. Keep abstracts free of CSS output.

### Configuring a module (`with`)

```scss
// library: _theme.scss
$primary: #0066ff !default;
$radius: 4px !default;

// consumer
@use "theme" with (
  $primary: #e91e63,
  $radius: 8px
);
```

Only `!default` variables can be configured. Configuration can only happen the first time a module is loaded.

### Index files

A folder with `_index.scss` can be loaded by folder name: `@use "components";` loads `components/_index.scss`.

### Migration from `@import`

Automated: `npx sass-migrator module --migrate-deps main.scss`. Manually: replace `@import "x";` with `@use "x";` and prefix members with the namespace, or `@forward` through an index file.

## 21. Built-in modules (global functions are deprecated)

Global functions like `darken()`, `lighten()`, `map-get()`, `percentage()`, `unquote()` are deprecated (Dart Sass 1.80+). Use the modules:

```scss
@use "sass:math";
@use "sass:map";
@use "sass:list";
@use "sass:string";
@use "sass:color";
@use "sass:meta";
@use "sass:selector";
```

| Deprecated | Use instead |
|---|---|
| `$a / $b` (division with slash) | `math.div($a, $b)` or `calc()` |
| `percentage($x)` | `math.percentage($x)` |
| `round()`, `ceil()`, `floor()`, `abs()` | `math.round()`, `math.ceil()`, `math.floor()`, `math.abs()` |
| `map-get($m, k)` | `map.get($m, k)` (supports nested: `map.get($m, a, b)`) |
| `map-merge()` | `map.merge()` (nested: `map.merge($m, a, $new)`) |
| `map-has-key()` | `map.has-key()` |
| `map-keys()` / `map-values()` | `map.keys()` / `map.values()` |
| `nth()`, `length()`, `append()`, `join()` | `list.nth()`, `list.length()`, `list.append()`, `list.join()` |
| `unquote()`, `quote()`, `str-index()` | `string.unquote()`, `string.quote()`, `string.index()` |
| `type-of()`, `inspect()` | `meta.type-of()`, `meta.inspect()` |
| `lighten($c, 10%)` / `darken()` | `color.adjust($c, $lightness: 10%)` or `color.scale($c, $lightness: 20%)` — or better native `color-mix()` |
| `transparentize()` / `rgba($c, .5)` | `color.adjust($c, $alpha: -0.5)` / `color.change($c, $alpha: 0.5)` |
| `mix($a, $b, 50%)` | `color.mix($a, $b, 50%)` |
| `red($c)`, `hue($c)` etc. | `color.channel($c, "red", $space: rgb)` |

Prefer `color.scale()` over `color.adjust()` for lightness (proportional, avoids hitting pure white/black). Prefer native CSS `color-mix()` when the color must change at runtime (themes).

**Math and units:**
```scss
@use "sass:math";

@function rem($px, $base: 16px) {
  @return math.div($px, $base) * 1rem;
}

.title { font-size: rem(24px); }  // 1.5rem

$ratio: math.div(16, 9);
$half: math.div(100%, 2);
```
- Don't mix incompatible units (`10px + 1em` errors). Use CSS `calc()` for runtime-mixed units: `calc(100% - #{$gutter})` — Sass passes `calc()` through and simplifies when possible; interpolation is often unnecessary now: `calc(100% - $gutter)` works in Dart Sass.
- `min()`/`max()`/`clamp()` with mixed units are emitted as CSS functions automatically.

## 22. Variables: Sass vs CSS custom properties

- **Sass `$variables`**: compile-time — breakpoints, map configs, loop data, values used in media queries, values used in Sass math.
- **CSS `--properties`**: runtime — themes, colors that change, per-component overrides, anything JS might change.
- Best practice: define tokens once in a Sass map and **generate** custom properties from it, so you have one source of truth:

```scss
@use "sass:map";

$colors: (
  "bg": #fafafa,
  "text": #1a1a1a,
  "primary": #0055cc,
  "danger": #c62828,
) !default;

$spacing: (
  "1": 0.25rem,
  "2": 0.5rem,
  "4": 1rem,
  "8": 2rem,
) !default;

:root {
  @each $name, $value in $colors {
    --color-#{$name}: #{$value};
  }
  @each $name, $value in $spacing {
    --space-#{$name}: #{$value};
  }
}

// Accessor with a helpful error
@function color($name) {
  @if not map.has-key($colors, $name) {
    @error "Unknown color `#{$name}`. Available: #{map.keys($colors)}";
  }
  @return var(--color-#{$name});
}

.alert { color: color("danger"); }
```

- Interpolate Sass values into custom properties with `#{}` (required: `--x: #{$value};`).
- Variable names: kebab-case `$font-size-base`. Sass treats `-` and `_` as identical in names — pick `-`.
- `!default` on every variable a library/theme exposes. `!global` almost never — avoid.
- Keep variables scoped: declare inside a rule or mixin if only used there.

## 23. Nesting rules

```scss
// ✅ Good: BEM with parent selector, shallow
.card {
  padding: 1rem;

  &__title { font-size: 1.25rem; }     // .card__title (Sass-only concatenation)
  &__body { color: var(--color-text-muted); }

  &--featured { border: 2px solid var(--color-primary); }

  &:hover,
  &:focus-within { box-shadow: var(--shadow-md); }

  &.is-active { outline: 2px solid; }

  @include mq("md") { padding: 2rem; }
}

// ❌ Bad: mirrors the DOM, high specificity, fragile
.page {
  .content {
    .sidebar {
      ul {
        li {
          a { color: red; }   // .page .content .sidebar ul li a
        }
      }
    }
  }
}
```

Rules:
- **Max 3 levels deep** (the "inception rule"); count `&__element` as zero extra specificity but still a level for readability.
- Nest **pseudo-classes, pseudo-elements, modifiers, states and media queries**; don't nest unrelated descendants.
- Order inside a rule: `@extend` (if used) → `@include`s with no content → declarations → nested pseudo/state → nested elements/modifiers → media queries.
- `&__x` concatenation hurts searchability (`grep .card__title` won't find it). Acceptable for BEM, but some teams forbid it — follow project convention.
- **Declarations after nested rules** (`mixed-decls`): Dart Sass changed behavior to match CSS nesting — declarations placed after nested rules are emitted in source order. Always put all declarations **before** nested rules to avoid warnings and surprises.
- `@at-root` to escape nesting when needed (rare).

## 24. Mixins, functions, placeholders, `@extend`

### When to use what

| Need | Use |
|---|---|
| Return a **value** | `@function` |
| Output **declarations / rules**, possibly with args or `@content` | `@mixin` |
| Share identical static rules among semantically related selectors | `%placeholder` + `@extend` (sparingly) |
| Runtime variation | CSS custom properties, not Sass |

### Mixins

```scss
@use "sass:map";
@use "tokens" as t;

// Media query mixin (mobile-first)
@mixin mq($bp) {
  @if not map.has-key(t.$breakpoints, $bp) {
    @error "Unknown breakpoint `#{$bp}`. Use one of: #{map.keys(t.$breakpoints)}";
  }
  @media (min-width: map.get(t.$breakpoints, $bp)) {
    @content;
  }
}

// Up to (exclusive) – use only when truly needed
@mixin mq-down($bp) {
  @media (max-width: (map.get(t.$breakpoints, $bp) - 0.02em)) {
    @content;
  }
}

// Focus ring
@mixin focus-ring($color: var(--color-focus), $offset: 2px) {
  &:focus-visible {
    outline: 2px solid $color;
    outline-offset: $offset;
  }
}

// Visually hidden
@mixin visually-hidden {
  position: absolute;
  width: 1px;
  height: 1px;
  margin: -1px;
  padding: 0;
  overflow: hidden;
  clip-path: inset(50%);
  white-space: nowrap;
  border: 0;
}

// Hover only on devices that can hover
@mixin hover {
  @media (hover: hover) and (pointer: fine) {
    &:hover { @content; }
  }
}

// Reduced motion guard
@mixin motion-safe {
  @media (prefers-reduced-motion: no-preference) { @content; }
}

// Usage
.button {
  @include focus-ring;
  @include hover { background: var(--color-primary-hover); }

  @include mq("md") { padding-inline: 1.5rem; }
}
```

Mixin rules:
- Name mixins by what they do (`truncate`, `focus-ring`), not how.
- Prefer keyword arguments for clarity: `@include button-variant($bg: red, $fg: white);`.
- Provide defaults for optional params; use `$args...` only when needed.
- Validate input with `@error` and guide users with `@warn`. Use `@debug` only during development.
- Don't write mixins for vendor prefixes — use Autoprefixer.
- Don't create a mixin for a single property with no logic (`@mixin display-flex { display: flex; }` is noise).
- Use `@content(args)` / `using ($x)` when the content block needs data from the mixin.

### Functions

```scss
@use "sass:math";
@use "sass:map";

// Fluid clamp generator: value scales between two viewport widths
@function fluid($min, $max, $min-vw: 20rem, $max-vw: 80rem) {
  $slope: math.div($max - $min, $max-vw - $min-vw);
  $intercept: $min - $slope * $min-vw;
  @return clamp(#{$min}, #{$intercept} + #{$slope * 100}vw, #{$max});
}

h1 { font-size: fluid(2rem, 3.5rem); }

// Spacing helper
@function space($step) {
  @return calc(#{$step} * var(--space-unit, 0.25rem));
}

// Strip unit
@function strip-unit($n) {
  @return math.div($n, $n * 0 + 1);
}
```

- Functions must be **pure** (no side effects, always `@return`).
- Prefix project functions if they could clash with CSS functions (don't name a Sass function `min`, `max`, `clamp`, `calc`, `var`, `env`, `url`, `color`... — careful: `color()` is also a CSS function; prefer `token-color()` or a namespace like `t.color()`).

### `@extend` & placeholders

```scss
%btn-reset {
  border: 0;
  background: none;
  padding: 0;
  font: inherit;
}

.icon-button { @extend %btn-reset; }
.link-button { @extend %btn-reset; }
```

- Only extend **placeholders** (`%name`), never real classes (unexpected selector bloat).
- Never `@extend` across media queries (not allowed) or across unrelated modules.
- Prefer mixins when in doubt — gzip handles repetition well, and mixins are more predictable.

## 25. Control flow & generating utilities

```scss
@use "sass:map";

$spacers: (0: 0, 1: 0.25rem, 2: 0.5rem, 3: 1rem, 4: 1.5rem, 5: 3rem);

@each $key, $value in $spacers {
  .u-mt-#{$key} { margin-block-start: $value !important; }
  .u-mb-#{$key} { margin-block-end: $value !important; }
}

// Responsive variants
@each $bp, $width in $breakpoints {
  @media (min-width: $width) {
    @each $key, $value in $spacers {
      .u-mt-#{$bp}-#{$key} { margin-block-start: $value !important; }
    }
  }
}

// Theme variants of a component
$button-variants: (
  "primary": (bg: var(--color-primary), fg: var(--color-on-primary)),
  "danger":  (bg: var(--color-danger),  fg: #fff),
);

@each $name, $v in $button-variants {
  .button--#{$name} {
    --button-bg: #{map.get($v, bg)};
    --button-fg: #{map.get($v, fg)};
  }
}
```

- Generate only what you use — loops can produce huge CSS. Estimate output size: keys × properties × breakpoints.
- Prefer `@each` over `@for` for named scales.
- `@if`/`@else if`/`@else` for configuration logic; use `==`, `!=`, `and`, `or`, `not`.
- Use `meta.type-of()` to validate argument types in shared mixins.

## 26. Comments & documentation

```scss
// Single-line comments are removed from the output — use these by default.

/* Multi-line comments are kept in expanded output (removed in compressed). */

/*! Loud comments are kept even in compressed output (licenses only). */

/// SassDoc style for public functions/mixins.
/// @param {Number} $px - Pixel value
/// @param {Number} $base [16px] - Root font size
/// @return {Number} rem value
@function rem($px, $base: 16px) { @return math.div($px, $base) * 1rem; }
```

Section headers for longer files:
```scss
// =============================================================================
// Card component
// =============================================================================
```

## 27. Compilation & tooling

- Compile: `sass src/scss/main.scss dist/css/main.css --style=compressed --source-map`
- Watch: `sass --watch src/scss:dist/css`
- Load paths instead of long relative paths: `sass --load-path=node_modules src/main.scss out.css`, then `@use "some-lib";`. In bundlers (Vite/webpack) configure `loadPaths` or use package imports (`@use "pkg:some-lib";` in newer Dart Sass).
- Vite: `api: "modern-compiler"` (or default in recent Vite) with `sass-embedded` for speed. Inject global abstracts via `additionalData: '@use "@/scss/abstracts" as *;'` — inject **only** abstracts (no CSS output), otherwise CSS is duplicated in every component.
- Silence deprecation warnings **only from dependencies**: `--quiet-deps`. Don't silence your own deprecations — fix them. Check them early with `--fatal-deprecation=import,global-builtin,slash-div`… if you want CI to fail on them.
- Always run **PostCSS + Autoprefixer** with a `browserslist` config (e.g. `"defaults and fully supports es6-module"` or `"> 0.5%, last 2 versions, not dead"`). Never hand-write vendor prefixes (exception: properties that only exist prefixed, like `-webkit-line-clamp`, `-webkit-text-size-adjust`, `-webkit-font-smoothing`).

## 28. Linting (Stylelint)

Recommended `.stylelintrc.json` (works for CSS; add SCSS config for `.scss`):

```json
{
  "extends": [
    "stylelint-config-standard-scss"
  ],
  "rules": {
    "selector-max-id": 0,
    "selector-max-compound-selectors": 3,
    "selector-max-specificity": "0,3,0",
    "max-nesting-depth": [3, { "ignore": ["pseudo-classes"], "ignoreAtRules": ["media", "container", "include", "supports"] }],
    "declaration-no-important": true,
    "color-no-hex": null,
    "color-named": "never",
    "selector-class-pattern": [
      "^(?:[a-z]+-)?[a-z0-9]+(?:-[a-z0-9]+)*(?:__[a-z0-9]+(?:-[a-z0-9]+)*)?(?:--[a-z0-9]+(?:-[a-z0-9]+)*)?$",
      { "message": "Use BEM: block__element--modifier (kebab-case)" }
    ],
    "scss/at-import-no-partial-leading-underscore": null,
    "scss/no-global-function-names": true,
    "scss/at-extend-no-missing-placeholder": true,
    "scss/dollar-variable-default": [true, { "ignore": "local" }],
    "unit-allowed-list": ["px", "rem", "em", "%", "vw", "vh", "dvh", "svh", "lvh", "cqi", "cqb", "ch", "lh", "fr", "deg", "turn", "ms", "s", "x", "dpi", "dppx"],
    "property-disallowed-list": ["float"]
  }
}
```

For plain CSS use `"extends": ["stylelint-config-standard"]` and drop the `scss/*` rules. Allow `declaration-no-important` in utility files via an override. Use Prettier for formatting, Stylelint for code quality.

---

## 29. Complete component example (SCSS)

```scss
// components/_card.scss
@use "../abstracts" as *;

.card {
  // Component API (overridable)
  --_pad: var(--card-padding, var(--space-4));
  --_bg: var(--card-bg, var(--color-surface));
  --_radius: var(--card-radius, var(--radius-lg));

  display: grid;
  gap: var(--space-3);
  padding: var(--_pad);
  border: 1px solid var(--color-border);
  border-radius: var(--_radius);
  background: var(--_bg);
  container-type: inline-size;

  @include hover { box-shadow: var(--shadow-md); }
  &:focus-within { outline: 2px solid var(--color-focus); outline-offset: 2px; }

  &__media {
    aspect-ratio: 16 / 9;
    inline-size: 100%;
    object-fit: cover;
    border-radius: calc(var(--_radius) - var(--_pad) / 2);
  }

  &__title {
    font-size: var(--text-lg);
    line-height: var(--leading-tight);
    text-wrap: balance;
  }

  &__body { color: var(--color-text-muted); }

  // Stretched link: whole card clickable, still one accessible link
  &__link {
    &::after {
      content: "";
      position: absolute;
      inset: 0;
    }
  }

  &:has(&__link) { position: relative; }

  &--featured {
    --card-bg: color-mix(in oklch, var(--color-primary) 8%, var(--color-surface));
    border-color: var(--color-primary);
  }

  @include mq("md") { --card-padding: var(--space-6); }
}

@container (inline-size >= 32rem) {
  .card:has(.card__media) {
    grid-template-columns: 12rem 1fr;
    align-items: start;
  }
}
```

Note: `&:has(&__link)` → compiles to `.card:has(.card__link)`.

## 30. Complete component example (plain CSS)

```css
@layer components {
  .button {
    --_bg: var(--button-bg, var(--color-primary));
    --_fg: var(--button-fg, var(--color-on-primary));

    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 0.5em;
    min-block-size: 2.75rem;               /* 44px touch target */
    padding: 0.5em 1.25em;
    border: 1px solid transparent;         /* visible in forced-colors */
    border-radius: var(--radius-md);
    background: var(--_bg);
    color: var(--_fg);
    font-weight: 600;
    line-height: 1.2;
    text-decoration: none;
    cursor: pointer;
    transition: background-color var(--duration-fast) var(--ease-out),
                translate var(--duration-fast) var(--ease-out);

    &:hover { --_bg: color-mix(in oklch, var(--button-bg, var(--color-primary)), black 12%); }
    &:active { translate: 0 1px; }
    &:focus-visible { outline: 2px solid var(--color-focus); outline-offset: 2px; }
    &:disabled,
    &[aria-disabled="true"] { opacity: 0.55; cursor: not-allowed; }

    & svg { inline-size: 1.25em; block-size: 1.25em; fill: currentColor; }
  }

  .button--secondary {
    --button-bg: transparent;
    --button-fg: var(--color-primary);
    border-color: currentColor;
  }

  .button--danger { --button-bg: var(--color-danger); }

  @media (forced-colors: active) {
    .button { border-color: ButtonText; }
  }
}
```

---

## 31. Review checklist (use before returning code)

**Correctness**
- [ ] No invented properties/values; valid syntax; no Sass syntax in plain `.css` files (no `$var`, `@include`, `&__x`).
- [ ] Works at 320px wide and on large screens; no horizontal overflow.
- [ ] Flex/grid children that hold long text have `min-width: 0` or `minmax(0, 1fr)`.

**Maintainability**
- [ ] Class-based selectors, specificity ≤ (0,2,0), no IDs, no `!important` (except utilities/a11y).
- [ ] BEM (or project convention) followed consistently.
- [ ] Values come from tokens; no magic numbers; z-index from scale.
- [ ] SCSS nesting ≤ 3 levels; declarations before nested rules.
- [ ] SCSS uses `@use`/`@forward`, `sass:*` modules, `math.div()` — no `@import`, no global built-ins, no slash division.
- [ ] Components don't set outer margins; layout handles spacing.

**Accessibility**
- [ ] Visible `:focus-visible` styles; outline never removed without replacement.
- [ ] Contrast ≥ 4.5:1 text, ≥ 3:1 UI/large text.
- [ ] `prefers-reduced-motion` respected; no essential info conveyed by color alone.
- [ ] Font sizes in `rem`; text resizable to 200%.
- [ ] Targets ≥ 24×24px (prefer 44×44).
- [ ] Forced-colors mode still shows borders/focus.

**Performance**
- [ ] Only `transform`/`opacity` animated; no `transition: all`.
- [ ] No unnecessary loops/utility explosion; no `@extend` of real classes.
- [ ] Media has dimensions / `aspect-ratio` (no layout shift).

**Modern features (use when appropriate)**
- [ ] `gap`, `clamp()`, `min()`, logical properties, `dvh/svh`.
- [ ] Container queries for reusable components.
- [ ] `@layer` for cascade order; `:where()` for low-specificity defaults; `:has()` instead of JS-toggled parent classes when simple.
- [ ] `color-mix()` / `oklch()` for derived colors; `light-dark()` or token swap for dark mode.

---

## 32. Quick reference: browser feature status (2026)

Safe to use without fallback in evergreen browsers:
flexbox, grid, `gap`, `subgrid`, custom properties, `clamp()/min()/max()`, `aspect-ratio`, logical properties, `:is()/:where()/:has()`, `:focus-visible`, native nesting, `@layer`, container size queries + `cq*` units, `dvh/svh/lvh`, `color-mix()`, `oklch()/oklab()`, `accent-color`, individual transform properties, `@property`, `inset`, media query range syntax, `text-wrap: balance`, `:user-invalid`, `light-dark()`, `@starting-style`, `<dialog>`/popover styling, relative color syntax.

Use as progressive enhancement (works partly / newer, page must still work without it):
`text-wrap: pretty`, `field-sizing`, `interpolate-size` / `calc-size()`, anchor positioning (`anchor-name`, `position-anchor`, `position-area`), scroll-driven animations (`animation-timeline`), view transitions, `@scope`, container style queries (`@container style(...)`), CSS `if()`, `reading-flow`, customizable `<select>` (`appearance: base-select`).

Pattern for enhancement:
```css
.tooltip { position: absolute; top: 100%; left: 0; }      /* baseline */

@supports (anchor-name: --a) {
  .trigger { anchor-name: --trigger; }
  .tooltip { position: fixed; position-anchor: --trigger; position-area: top; top: auto; left: auto; }
}
```

Always write the baseline first, then enhance inside `@supports` (or rely on invalid-declaration fallback: write the old value, then the new one below it).

```css
.hero {
  min-height: 100vh;   /* fallback */
  min-height: 100dvh;  /* modern */
}
```
