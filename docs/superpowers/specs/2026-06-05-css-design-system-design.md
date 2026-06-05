# CSS Design System — Spec

**Date:** 2026-06-05
**Reference:** https://rbeltaliev.github.io/brainbox_i/index.html

## Goal

Implement a full CSS design system for the BrainBox VC Rails app, styled to match the reference page's visual language: warm off-white background, blue accent, Onest + Geologica fonts, clean card-based UI.

## Scope

All views: shared layouts (application, partner), home, partner dashboard, mentor dashboard, sessions/login, mentor join form, startup request form, startup pages, monthly update pages.

## File Structure

Six CSS files under `app/assets/stylesheets/`, all served by Propshaft automatically:

```
app/assets/stylesheets/
  variables.css      # CSS custom properties, reset, html/body base
  layout.css         # nav, header, page wrapper, section, footer
  typography.css     # h1–h4, eyebrow, hero-sub, body text scale
  components.css     # btn, card, tag, avatar, mentor-card, step, stat
  forms.css          # inputs, labels, form groups, flash messages
  utilities.css      # .container, spacing helpers, flex utilities
```

Google Fonts (`Onest` + `Geologica`) added to `<head>` in `application.html.erb` and `partner.html.erb`.

## Design Tokens (`variables.css`)

```css
:root {
  --bg: #f4f2ee;
  --white: #ffffff;
  --dark: #12151f;
  --text: #12151f;
  --text-2: #444c5e;
  --text-3: #8891a6;
  --accent: #1847e3;
  --accent-hover: #1238c0;
  --accent-light: #eef1fd;
  --accent-muted: #c7d0f9;
  --border: #e0dcd4;
  --border-light: #ebebee;
  --shadow: 0 1px 3px rgba(18,21,31,.06);
  --shadow-md: 0 8px 32px rgba(18,21,31,.10);
  --shadow-lg: 0 24px 64px rgba(18,21,31,.14);
  --radius: 10px;
  --radius-lg: 16px;
  --radius-pill: 100px;
}
```

Reset: `box-sizing: border-box`, `margin: 0`, `padding: 0` on `*, *::before, *::after`.

Body: `font-family: 'Onest', sans-serif; background: var(--bg); color: var(--text); -webkit-font-smoothing: antialiased; overflow-x: hidden;`

## Layout (`layout.css`)

**Nav:**
- Fixed, 60px height, `z-index: 100`
- Background: `rgba(244,242,238,.88)` with `backdrop-filter: blur(16px)`
- Bottom border: `1px solid var(--border)`
- Logo: Geologica font, 700 weight, accent color on `_I` suffix
- Nav links: 14px, pill hover with `--accent-light`
- Body gets `padding-top: 60px` to offset fixed nav

**Page wrapper:**
- `.page-wrapper`: `max-width: 1100px; margin: 0 auto; padding: 32px`
- Used on all internal app pages (dashboard, forms, etc.)

**Footer:**
- `border-top: 1px solid var(--border); padding: 48px 32px`
- Inner: flex, space-between, wraps on mobile

## Typography (`typography.css`)

| Element   | Font       | Size                        | Weight | Letter-spacing |
|-----------|------------|-----------------------------|--------|----------------|
| h1        | Geologica  | clamp(40px, 6.5vw, 76px)   | 900    | -0.04em        |
| h2        | Geologica  | clamp(28px, 4vw, 44px)     | 800    | -0.03em        |
| h3        | Geologica  | 22px                        | 700    | -0.02em        |
| h4        | Geologica  | 16px                        | 700    | -0.01em        |
| .eyebrow  | Onest      | 11px, uppercase             | 700    | 0.12em         |
| body      | Onest      | 16px                        | 400    | —              |
| .text-2   | —          | inherit                     | —      | —              |

## Components (`components.css`)

**Buttons:**
- Base `.btn`: Onest, 14px, 600 weight, pill border-radius, `inline-flex`, `gap: 6px`
- `.btn-primary`: `--accent` bg, white text; hover `--accent-hover`
- `.btn-ghost`: transparent, `--border` border; hover white bg
- `.btn-white`: white bg, `--text`; hover `--bg`
- `.btn-lg`: `padding: 14px 28px; font-size: 15px`

**Cards:**
- `.card`: white bg, `1px solid var(--border)`, `border-radius: var(--radius-lg)`, `padding: 24px`, `box-shadow: var(--shadow)`
- Hover variant: `border-color: var(--accent-muted); box-shadow: var(--shadow-md)`

**Tags:**
- `.tag`: 11px, 500 weight, `padding: 3px 9px`, pill radius
- `.tag-blue`: `--accent-light` bg, `--accent` text
- `.tag-grey`: `--bg` bg, `--text-2` text, `--border` border
- `.tag-green`: `#dcfce7` bg, `#16a34a` text

**Avatar:**
- `.avatar`: 44px circle, `--accent-light` bg, `--accent-muted` border, Geologica initials

**Mentor card:**
- `.mentor-card`: white bg, border, `border-radius: var(--radius-lg)`, flex row with avatar + text
- Hover: accent-muted border + shadow-md transition

**Step:**
- `.step`: white card with `border-radius: var(--radius-lg)`, `padding: 28px 24px`
- `.step-num`: 34px circle, `--accent-light` bg, `--accent` text

**Stat:**
- `.stat-num`: Geologica, 52px, 900 weight
- `.stat-label`: 13px, `--text-2`

## Forms (`forms.css`)

- `input`, `textarea`, `select`: white bg, `1px solid var(--border)`, `border-radius: var(--radius)`, `padding: 10px 14px`, full width
- Focus: `outline: none; border-color: var(--accent-muted); box-shadow: 0 0 0 3px var(--accent-light)`
- `label`: 13px, `--text-2`, `font-weight: 500`, `display: block; margin-bottom: 6px`
- `.form-group`: `display: flex; flex-direction: column; gap: 4px; margin-bottom: 16px`
- Submit: uses `.btn.btn-primary` — no extra CSS needed
- Flash `.flash-notice`: small pill, green tint (`#dcfce7` bg, `#16a34a` text)
- Flash `.flash-alert`: small pill, red tint (`#fee2e2` bg, `#dc2626` text)

## Utilities (`utilities.css`)

- `.container`: `max-width: 1100px; margin: 0 auto; padding: 0 32px`
- `.flex`: `display: flex`
- `.flex-col`: `display: flex; flex-direction: column`
- `.items-center`: `align-items: center`
- `.justify-between`: `justify-content: space-between`
- `.gap-*`: gap-4 (4px), gap-8 (8px), gap-12 (12px), gap-16 (16px), gap-24 (24px), gap-32 (32px)
- `.mt-*`, `.mb-*`: margin-top/bottom in the same scale

## Responsive

- Nav links hidden on mobile (`< 768px`), shown on desktop
- Grids collapse to single column on mobile
- `.page-wrapper` padding reduces to `16px` on mobile
- Dark block stacks vertically on mobile

## Views to Update

The following views need HTML class updates to use the new CSS:

| File | Changes needed |
|------|---------------|
| `layouts/application.html.erb` | Add Google Fonts, add nav classes, `page-wrapper` to body |
| `layouts/partner.html.erb` | Same as above |
| `layouts/startup.html.erb` | Same as above |
| `home/show.html.erb` | Add hero section markup with correct classes |
| `sessions/new.html.erb` | Wrap in card, add form classes, style flash |
| `auth/magic_links/new.html.erb` | Same as sessions |
| `mentors/show.html.erb` | Wrap form in card, add form classes |
| `partner/dashboards/show.html.erb` | Add page-wrapper, card layout |
| `partner/startups/index.html.erb` | Card grid for startups |
| `partner/startups/show.html.erb` | Card + typography |
| `partner/monthly_updates/index.html.erb` | List with cards |
| `partner/monthly_updates/new.html.erb` | Form with form classes |
| `startup_requests/new.html.erb` | Form with form classes |
| `mentor/dashboards/show.html.erb` | Page wrapper + card |
