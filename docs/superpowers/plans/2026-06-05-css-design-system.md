# CSS Design System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a six-file CSS design system matching the brainbox_i reference page across all Rails views.

**Architecture:** Six scoped CSS files (`variables`, `layout`, `typography`, `components`, `forms`, `utilities`) imported via `application.css`. All layouts get Google Fonts. Views get HTML class updates to use the design system.

**Tech Stack:** Rails 8, Propshaft (no preprocessor), plain CSS, Google Fonts (Onest + Geologica)

---

## File Map

| Action | Path |
|--------|------|
| Modify | `app/assets/stylesheets/application.css` |
| Create | `app/assets/stylesheets/variables.css` |
| Create | `app/assets/stylesheets/layout.css` |
| Create | `app/assets/stylesheets/typography.css` |
| Create | `app/assets/stylesheets/components.css` |
| Create | `app/assets/stylesheets/forms.css` |
| Create | `app/assets/stylesheets/utilities.css` |
| Modify | `app/views/layouts/application.html.erb` |
| Modify | `app/views/layouts/partner.html.erb` |
| Modify | `app/views/layouts/startup.html.erb` |
| Modify | `app/views/home/show.html.erb` |
| Modify | `app/views/sessions/new.html.erb` |
| Modify | `app/views/auth/magic_links/new.html.erb` |
| Modify | `app/views/mentors/show.html.erb` |
| Modify | `app/views/partner/dashboards/show.html.erb` |
| Modify | `app/views/partner/startups/index.html.erb` |
| Modify | `app/views/partner/startups/show.html.erb` |
| Modify | `app/views/partner/monthly_updates/index.html.erb` |
| Modify | `app/views/partner/monthly_updates/new.html.erb` |
| Modify | `app/views/startup_requests/_form.html.erb` |
| Modify | `app/views/startup_requests/new.html.erb` |
| Modify | `app/views/startup_requests/edit.html.erb` |
| Modify | `app/views/mentor/dashboards/show.html.erb` |

---

### Task 1: CSS entry point — wire up @imports in application.css

Propshaft rewrites `@import` paths in CSS to include digest fingerprints, so this is the correct way to bundle multiple CSS files.

**Files:**
- Modify: `app/assets/stylesheets/application.css`

- [ ] **Step 1: Replace application.css with import manifest**

Replace the entire contents of `app/assets/stylesheets/application.css` with:

```css
@import "variables.css";
@import "layout.css";
@import "typography.css";
@import "components.css";
@import "forms.css";
@import "utilities.css";
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/application.css
git commit -m "chore: set application.css as CSS import manifest"
```

---

### Task 2: variables.css — design tokens, reset, body base

**Files:**
- Create: `app/assets/stylesheets/variables.css`

- [ ] **Step 1: Create variables.css**

```css
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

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

html { font-size: 16px; scroll-behavior: smooth; }

body {
  font-family: 'Onest', sans-serif;
  background: var(--bg);
  color: var(--text);
  -webkit-font-smoothing: antialiased;
  overflow-x: hidden;
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/variables.css
git commit -m "feat: add CSS design tokens and base reset"
```

---

### Task 3: layout.css — nav, page wrapper, footer

**Files:**
- Create: `app/assets/stylesheets/layout.css`

- [ ] **Step 1: Create layout.css**

```css
/* ── NAV ── */
.nav {
  position: fixed; top: 0; left: 0; right: 0; z-index: 100;
  height: 60px;
  background: rgba(244,242,238,.88);
  backdrop-filter: blur(16px); -webkit-backdrop-filter: blur(16px);
  border-bottom: 1px solid var(--border);
  display: flex; align-items: center;
  padding: 0 32px; gap: 8px;
}

.nav-logo {
  font-family: 'Geologica', sans-serif; font-size: 15px; font-weight: 700;
  letter-spacing: -0.04em; color: var(--text); text-decoration: none; flex-shrink: 0;
}
.nav-logo .accent { color: var(--accent); }
.nav-spacer { flex: 1; }
.nav-sep { width: 1px; height: 20px; background: var(--border); margin: 0 8px; }

.nav-links { display: flex; align-items: center; gap: 2px; }
.nav-link {
  font-size: 14px; font-weight: 500; color: var(--text-2);
  text-decoration: none; padding: 6px 14px;
  border-radius: var(--radius-pill);
  transition: background .15s, color .15s;
}
.nav-link:hover { background: var(--accent-light); color: var(--accent); }

body { padding-top: 60px; }

/* ── PAGE WRAPPER ── */
.page-wrapper {
  max-width: 1100px; margin: 0 auto; padding: 32px;
}

/* ── FOOTER ── */
footer {
  border-top: 1px solid var(--border); padding: 48px 32px; margin-top: 48px;
}
.footer-inner {
  max-width: 1100px; margin: 0 auto;
  display: flex; justify-content: space-between; flex-wrap: wrap; gap: 32px;
}
.footer-bottom {
  border-top: 1px solid var(--border); margin-top: 40px; padding-top: 24px;
  text-align: center; font-size: 12px; color: var(--text-3);
}

@media (max-width: 768px) {
  .nav { padding: 0 16px; }
  .nav-links { display: none; }
  .page-wrapper { padding: 16px; }
  .footer-inner { flex-direction: column; }
}
@media (min-width: 768px) {
  .nav-links { display: flex; }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/layout.css
git commit -m "feat: add nav, page wrapper, and footer layout styles"
```

---

### Task 4: typography.css — heading scale, eyebrow, text helpers

**Files:**
- Create: `app/assets/stylesheets/typography.css`

- [ ] **Step 1: Create typography.css**

```css
h1 {
  font-family: 'Geologica', sans-serif;
  font-size: clamp(40px, 6.5vw, 76px);
  font-weight: 900; letter-spacing: -0.04em; line-height: 1.05;
  color: var(--text); margin-bottom: 24px;
}
h1 .blue { color: var(--accent); }

h2 {
  font-family: 'Geologica', sans-serif;
  font-size: clamp(28px, 4vw, 44px);
  font-weight: 800; letter-spacing: -0.03em; line-height: 1.12;
  color: var(--text);
}

h3 {
  font-family: 'Geologica', sans-serif;
  font-size: 22px; font-weight: 700; letter-spacing: -0.02em; line-height: 1.2;
  color: var(--text); margin-bottom: 12px;
}

h4 {
  font-family: 'Geologica', sans-serif;
  font-size: 16px; font-weight: 700; letter-spacing: -0.01em;
  color: var(--text); margin-bottom: 8px;
}

p { line-height: 1.65; color: var(--text-2); margin-bottom: 16px; }
p:last-child { margin-bottom: 0; }

.eyebrow {
  font-size: 11px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.12em; color: var(--accent); margin-bottom: 12px;
}

.text-2 { color: var(--text-2); }
.text-3 { color: var(--text-3); }

.hero-sub {
  font-size: clamp(16px, 1.8vw, 19px); color: var(--text-2);
  line-height: 1.65; max-width: 600px; margin: 0 auto 40px;
}

.section-desc {
  font-size: 16px; color: var(--text-2); line-height: 1.65;
  margin-top: 12px; max-width: 560px;
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/typography.css
git commit -m "feat: add typography scale — headings, eyebrow, text helpers"
```

---

### Task 5: components.css — buttons, cards, tags, avatars, mentor cards, steps, stats

**Files:**
- Create: `app/assets/stylesheets/components.css`

- [ ] **Step 1: Create components.css**

```css
/* ── BUTTONS ── */
.btn {
  font-family: 'Onest', sans-serif; font-size: 14px; font-weight: 600;
  padding: 9px 20px; border-radius: var(--radius-pill); border: none;
  cursor: pointer; transition: background .15s, color .15s, border-color .15s;
  text-decoration: none; display: inline-flex; align-items: center;
  gap: 6px; white-space: nowrap;
}
.btn-primary { background: var(--accent); color: var(--white); }
.btn-primary:hover { background: var(--accent-hover); }
.btn-ghost { background: none; color: var(--text-2); border: 1px solid var(--border); }
.btn-ghost:hover { background: var(--white); color: var(--text); }
.btn-white { background: var(--white); color: var(--text); }
.btn-white:hover { background: var(--bg); }
.btn-lg { padding: 14px 28px; font-size: 15px; }

/* ── CARDS ── */
.card {
  background: var(--white); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 24px;
  box-shadow: var(--shadow);
}
.card:hover {
  border-color: var(--accent-muted); box-shadow: var(--shadow-md);
  transition: border-color .2s, box-shadow .2s;
}

/* ── TAGS ── */
.tags { display: flex; flex-wrap: wrap; gap: 5px; }
.tag {
  font-size: 11px; font-weight: 500; padding: 3px 9px;
  border-radius: var(--radius-pill);
}
.tag-blue { background: var(--accent-light); color: var(--accent); }
.tag-grey { background: var(--bg); color: var(--text-2); border: 1px solid var(--border); }
.tag-green { background: #dcfce7; color: #16a34a; }

/* ── AVATAR ── */
.avatar {
  width: 44px; height: 44px; border-radius: 50%;
  background: var(--accent-light); border: 2px solid var(--accent-muted);
  flex-shrink: 0; display: flex; align-items: center; justify-content: center;
  font-size: 13px; font-weight: 800; color: var(--accent);
  font-family: 'Geologica', sans-serif; letter-spacing: -0.02em;
}

/* ── MENTOR CARD ── */
.mentor-card {
  background: var(--white); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 18px 20px;
  display: flex; gap: 14px; align-items: flex-start;
}
.mentor-card:hover {
  border-color: var(--accent-muted); box-shadow: var(--shadow-md);
  transition: border-color .2s, box-shadow .2s;
}
.mentor-name { font-size: 14px; font-weight: 700; margin-bottom: 3px; }
.mentor-role { font-size: 12px; color: var(--text-2); line-height: 1.45; margin-bottom: 10px; }

/* ── STEPS ── */
.steps { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 20px; }
.step {
  background: var(--white); border: 1px solid var(--border);
  border-radius: var(--radius-lg); padding: 28px 24px;
}
.step-num {
  width: 34px; height: 34px; border-radius: 50%;
  background: var(--accent-light); color: var(--accent);
  font-size: 13px; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
  margin-bottom: 16px;
}
.step-title { font-size: 15px; font-weight: 700; margin-bottom: 8px; }
.step-desc { font-size: 13px; color: var(--text-2); line-height: 1.55; }

/* ── STATS ── */
.stats-grid {
  display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 32px;
}
.stat { text-align: center; }
.stat-num {
  font-family: 'Geologica', sans-serif; font-size: 52px; font-weight: 900;
  letter-spacing: -0.04em; color: var(--text); line-height: 1;
}
.stat-num em { color: var(--accent); font-style: normal; font-size: 36px; }
.stat-label { font-size: 13px; color: var(--text-2); margin-top: 8px; line-height: 1.4; }

/* ── GRID LAYOUTS ── */
.mentors-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(310px, 1fr)); gap: 14px; }
.card-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 16px; }
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/components.css
git commit -m "feat: add button, card, tag, avatar, and grid components"
```

---

### Task 6: forms.css — inputs, labels, form groups, flash messages

**Files:**
- Create: `app/assets/stylesheets/forms.css`

- [ ] **Step 1: Create forms.css**

```css
/* ── FORM ELEMENTS ── */
input[type="text"],
input[type="email"],
input[type="password"],
input[type="number"],
input[type="file"],
textarea,
select {
  display: block; width: 100%;
  background: var(--white); color: var(--text);
  border: 1px solid var(--border); border-radius: var(--radius);
  padding: 10px 14px; font-family: 'Onest', sans-serif; font-size: 14px;
  transition: border-color .15s, box-shadow .15s;
}
input[type="text"]:focus,
input[type="email"]:focus,
input[type="password"]:focus,
input[type="number"]:focus,
textarea:focus,
select:focus {
  outline: none;
  border-color: var(--accent-muted);
  box-shadow: 0 0 0 3px var(--accent-light);
}
textarea { min-height: 100px; resize: vertical; }

label {
  display: block; font-size: 13px; font-weight: 500;
  color: var(--text-2); margin-bottom: 6px;
}

.form-group { display: flex; flex-direction: column; gap: 4px; margin-bottom: 16px; }

/* ── FORM CARD WRAPPER ── */
.form-card {
  max-width: 480px; margin: 48px auto; padding: 36px;
  background: var(--white); border: 1px solid var(--border);
  border-radius: var(--radius-lg); box-shadow: var(--shadow-md);
}
.form-card h1 { font-size: 26px; margin-bottom: 8px; }
.form-card .form-subtitle {
  font-size: 14px; color: var(--text-2); margin-bottom: 28px;
}

/* ── FLASH MESSAGES ── */
.flash {
  display: inline-flex; align-items: center; gap: 8px;
  padding: 8px 16px; border-radius: var(--radius-pill);
  font-size: 13px; font-weight: 500; margin-bottom: 20px;
}
.flash-notice { background: #dcfce7; color: #16a34a; }
.flash-alert  { background: #fee2e2; color: #dc2626; }

/* ── ERRORS ── */
.form-errors {
  background: #fee2e2; border: 1px solid #fecaca;
  border-radius: var(--radius); padding: 12px 16px; margin-bottom: 20px;
}
.form-errors p { color: #dc2626; font-size: 13px; margin-bottom: 4px; }
.form-errors p:last-child { margin-bottom: 0; }
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/forms.css
git commit -m "feat: add form input, label, flash, and error styles"
```

---

### Task 7: utilities.css — container, flex, gap, margin helpers

**Files:**
- Create: `app/assets/stylesheets/utilities.css`

- [ ] **Step 1: Create utilities.css**

```css
.container { max-width: 1100px; margin: 0 auto; padding: 0 32px; }

.flex     { display: flex; }
.flex-col { display: flex; flex-direction: column; }
.items-center    { align-items: center; }
.items-start     { align-items: flex-start; }
.justify-between { justify-content: space-between; }
.justify-center  { justify-content: center; }
.flex-wrap       { flex-wrap: wrap; }
.flex-1          { flex: 1; }

.gap-4  { gap: 4px; }
.gap-8  { gap: 8px; }
.gap-12 { gap: 12px; }
.gap-16 { gap: 16px; }
.gap-24 { gap: 24px; }
.gap-32 { gap: 32px; }

.mt-4  { margin-top: 4px; }
.mt-8  { margin-top: 8px; }
.mt-12 { margin-top: 12px; }
.mt-16 { margin-top: 16px; }
.mt-24 { margin-top: 24px; }
.mt-32 { margin-top: 32px; }
.mt-48 { margin-top: 48px; }

.mb-4  { margin-bottom: 4px; }
.mb-8  { margin-bottom: 8px; }
.mb-12 { margin-bottom: 12px; }
.mb-16 { margin-bottom: 16px; }
.mb-24 { margin-bottom: 24px; }
.mb-32 { margin-bottom: 32px; }
.mb-48 { margin-bottom: 48px; }

.text-center { text-align: center; }
.text-right  { text-align: right; }

.w-full { width: 100%; }

@media (max-width: 768px) {
  .container { padding: 0 16px; }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/utilities.css
git commit -m "feat: add utility classes — container, flex, gap, margin"
```

---

### Task 8: Update layouts — add Google Fonts to all three layouts

Add Google Fonts (`Onest` + `Geologica`) and nav classes to `application.html.erb`, `partner.html.erb`, and `startup.html.erb`.

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Modify: `app/views/layouts/partner.html.erb`
- Modify: `app/views/layouts/startup.html.erb`

- [ ] **Step 1: Update app/views/layouts/application.html.erb**

Replace the entire file:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title><%= content_for(:title) || "Brainbox VC" %></title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="application-name" content="Brainbox VC">
    <meta name="mobile-web-app-capable" content="yes">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= yield :head %>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Onest:wght@400;500;600;700&family=Geologica:wght@400;500;600;700;900&display=swap" rel="stylesheet">
    <link rel="icon" href="/icon.png" type="image/png">
    <link rel="icon" href="/icon.svg" type="image/svg+xml">
    <link rel="apple-touch-icon" href="/icon.png">
    <%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>
  <body>
    <header>
      <nav class="nav">
        <%= link_to root_path, class: "nav-logo" do %>
          BrainBox <span class="accent">VC</span>
        <% end %>
        <div class="nav-spacer"></div>
        <div class="nav-links">
          <% if authenticated? %>
            <%= link_to "Dashboard", dashboard_path(current_user), class: "nav-link" %>
            <%= link_to "Mentors", mentor_path, class: "nav-link" %>
            <%= button_to "Logout", session_path, method: :delete, class: "btn btn-ghost", form: { style: "display:inline" } %>
          <% else %>
            <%= link_to "Mentors", mentor_path, class: "nav-link" %>
            <%= link_to "Login", login_path, class: "btn btn-primary" %>
          <% end %>
        </div>
      </nav>
    </header>
    <%= yield %>
  </body>
</html>
```

- [ ] **Step 2: Update app/views/layouts/partner.html.erb**

Replace the entire file:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title><%= content_for(:title) || "Brainbox VC" %></title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="application-name" content="Brainbox VC">
    <meta name="mobile-web-app-capable" content="yes">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= yield :head %>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Onest:wght@400;500;600;700&family=Geologica:wght@400;500;600;700;900&display=swap" rel="stylesheet">
    <link rel="icon" href="/icon.png" type="image/png">
    <link rel="icon" href="/icon.svg" type="image/svg+xml">
    <link rel="apple-touch-icon" href="/icon.png">
    <%= stylesheet_link_tag :app, "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>
  <body>
    <header>
      <nav class="nav">
        <%= link_to root_path, class: "nav-logo" do %>
          BrainBox <span class="accent">VC</span>
        <% end %>
        <div class="nav-spacer"></div>
        <div class="nav-links">
          <%= link_to "Dashboard", partner_dashboard_path, class: "nav-link" %>
          <%= link_to "My Startups", partner_startups_path, class: "nav-link" %>
          <%= button_to "Logout", session_path, method: :delete, class: "btn btn-ghost", form: { style: "display:inline" } %>
        </div>
      </nav>
    </header>
    <%= yield %>
  </body>
</html>
```

- [ ] **Step 3: Update app/views/layouts/startup.html.erb**

Replace the entire file:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title>Brainbox VC</title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Onest:wght@400;500;600;700&family=Geologica:wght@400;500;600;700;900&display=swap" rel="stylesheet">
    <%= stylesheet_link_tag "application" %>
    <%= javascript_importmap_tags %>
    <%= csrf_meta_tags %>
  </head>
  <body>
    <%= yield %>
  </body>
</html>
```

- [ ] **Step 4: Commit**

```bash
git add app/views/layouts/application.html.erb app/views/layouts/partner.html.erb app/views/layouts/startup.html.erb
git commit -m "feat: add Google Fonts and nav classes to all layouts"
```

---

### Task 9: Update auth views — sessions/new, magic_links/new

**Files:**
- Modify: `app/views/sessions/new.html.erb`
- Modify: `app/views/auth/magic_links/new.html.erb`

- [ ] **Step 1: Update app/views/sessions/new.html.erb**

Replace the entire file:

```erb
<% if flash[:alert] %>
  <div class="flash flash-alert"><%= flash[:alert] %></div>
<% end %>
<% if flash[:notice] %>
  <div class="flash flash-notice"><%= flash[:notice] %></div>
<% end %>

<div class="form-card">
  <h1>Sign in</h1>
  <p class="form-subtitle">Enter your credentials to access your account.</p>

  <%= form_with url: session_path do |form| %>
    <div class="form-group">
      <%= form.label :email_address, "Email" %>
      <%= form.email_field :email_address, required: true, autofocus: true,
            autocomplete: "username", placeholder: "you@example.com",
            value: params[:email_address] %>
    </div>
    <div class="form-group">
      <%= form.label :password, "Password" %>
      <%= form.password_field :password, required: true,
            autocomplete: "current-password", placeholder: "••••••••", maxlength: 72 %>
    </div>
    <%= form.submit "Sign in", class: "btn btn-primary w-full mt-8" %>
  <% end %>

  <p class="mt-16 text-center" style="font-size:13px;">
    <%= link_to "Forgot password?", new_password_path, style: "color:var(--accent)" %>
  </p>
</div>
```

- [ ] **Step 2: Update app/views/auth/magic_links/new.html.erb**

Replace the entire file:

```erb
<% if notice %>
  <div class="flash flash-notice"><%= notice %></div>
<% end %>
<% if alert %>
  <div class="flash flash-alert"><%= alert %></div>
<% end %>

<div class="form-card">
  <h1>Sign in with Magic Link</h1>
  <p class="form-subtitle">We'll email you a link to sign in instantly — no password needed.</p>

  <%= form_with url: auth_magic_links_path do |f| %>
    <div class="form-group">
      <%= f.label :email_address, "Email" %>
      <%= f.email_field :email_address, required: true, autofocus: true,
            placeholder: "you@example.com" %>
    </div>
    <%= f.submit "Send magic link", class: "btn btn-primary w-full mt-8" %>
  <% end %>
</div>
```

- [ ] **Step 3: Commit**

```bash
git add app/views/sessions/new.html.erb app/views/auth/magic_links/new.html.erb
git commit -m "feat: style session and magic link auth views"
```

---

### Task 10: Update mentor join view

**Files:**
- Modify: `app/views/mentors/show.html.erb`

- [ ] **Step 1: Update app/views/mentors/show.html.erb**

Replace the entire file:

```erb
<% if notice %>
  <div class="flash flash-notice"><%= notice %></div>
<% end %>

<div class="form-card">
  <h1>Join as a Mentor</h1>
  <p class="form-subtitle">Share your expertise with the next generation of founders.</p>

  <%= form_with url: mentor_path, scope: :user do |f| %>
    <div class="form-group">
      <%= f.label :first_name, "First name" %>
      <%= f.text_field :first_name, required: true, placeholder: "Ada" %>
    </div>
    <div class="form-group">
      <%= f.label :last_name, "Last name" %>
      <%= f.text_field :last_name, required: true, placeholder: "Lovelace" %>
    </div>
    <div class="form-group">
      <%= f.label :email_address, "Email" %>
      <%= f.email_field :email_address, required: true, placeholder: "you@example.com" %>
    </div>
    <%= f.submit "Register as Mentor", class: "btn btn-primary w-full mt-8" %>
  <% end %>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/mentors/show.html.erb
git commit -m "feat: style mentor join form view"
```

---

### Task 11: Update partner views — dashboard, startups index/show, monthly updates

**Files:**
- Modify: `app/views/partner/dashboards/show.html.erb`
- Modify: `app/views/partner/startups/index.html.erb`
- Modify: `app/views/partner/startups/show.html.erb`
- Modify: `app/views/partner/monthly_updates/index.html.erb`
- Modify: `app/views/partner/monthly_updates/new.html.erb`

- [ ] **Step 1: Update app/views/partner/dashboards/show.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow">Partner Dashboard</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;">Welcome back</h1>
  </div>

  <div class="flex gap-16 flex-wrap">
    <a href="<%= partner_startups_path %>" class="card" style="flex:1; min-width:200px; text-decoration:none; color:inherit;">
      <h4>My Startups</h4>
      <p style="font-size:13px;">View and manage your portfolio companies.</p>
    </a>
  </div>
</div>
```

- [ ] **Step 2: Update app/views/partner/startups/index.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow">Portfolio</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;">My Startups</h1>
  </div>

  <div class="card-grid">
    <% @startups.each do |startup| %>
      <%= link_to partner_startup_path(startup), class: "card", style: "text-decoration:none; color:inherit;" do %>
        <h4><%= startup.name %></h4>
        <p style="font-size:13px;">View details →</p>
      <% end %>
    <% end %>
  </div>
</div>
```

- [ ] **Step 3: Update app/views/partner/startups/show.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow">Startup</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;"><%= @startup.name %></h1>
  </div>

  <div class="card">
    <h4>Monthly Updates</h4>
    <p style="font-size:13px; margin-bottom:16px;">Review submitted updates from this startup.</p>
    <%= link_to "View Monthly Updates", partner_startup_monthly_updates_path(@startup), class: "btn btn-primary" %>
  </div>
</div>
```

- [ ] **Step 4: Update app/views/partner/monthly_updates/index.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="flex items-center justify-between mb-32 flex-wrap gap-16">
    <div>
      <p class="eyebrow">Monthly Updates</p>
      <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;"><%= @startup.name %></h1>
    </div>
    <%= link_to "Add Update", new_partner_startup_monthly_update_path(@startup), class: "btn btn-primary" %>
  </div>

  <% if @monthly_updates.empty? %>
    <div class="card text-center">
      <p>No updates yet.</p>
    </div>
  <% else %>
    <div class="flex flex-col gap-16">
      <% @monthly_updates.each do |update| %>
        <div class="card">
          <div class="flex items-center justify-between mb-12">
            <span class="tag tag-<%= update.status == 'processed' ? 'green' : 'grey' %>"><%= update.status.humanize %></span>
            <span style="font-size:12px; color:var(--text-3);"><%= update.created_at.strftime("%B %d, %Y") %></span>
          </div>
          <% if update.ai_summary.present? %>
            <p style="font-size:14px;"><%= update.ai_summary %></p>
          <% end %>
        </div>
      <% end %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 5: Update app/views/partner/monthly_updates/new.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow"><%= @startup.name %></p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;">New Monthly Update</h1>
  </div>

  <div class="card" style="max-width: 560px;">
    <%= form_with url: partner_startup_monthly_updates_path(@startup), multipart: true do |f| %>
      <div class="form-group">
        <%= label_tag :transcript_file, "Upload transcript (.txt, max 5MB)" %>
        <%= file_field_tag :transcript_file, accept: ".txt" %>
      </div>
      <%= f.submit "Upload", class: "btn btn-primary mt-8" %>
    <% end %>
  </div>
</div>
```

- [ ] **Step 6: Commit**

```bash
git add app/views/partner/dashboards/show.html.erb \
        app/views/partner/startups/index.html.erb \
        app/views/partner/startups/show.html.erb \
        app/views/partner/monthly_updates/index.html.erb \
        app/views/partner/monthly_updates/new.html.erb
git commit -m "feat: style partner dashboard, startups, and monthly update views"
```

---

### Task 12: Update mentor dashboard and startup request form

**Files:**
- Modify: `app/views/mentor/dashboards/show.html.erb`
- Modify: `app/views/startup_requests/_form.html.erb`

- [ ] **Step 1: Update app/views/mentor/dashboards/show.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow">Mentor</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;">Mentor Dashboard</h1>
  </div>
  <div class="card" style="max-width:560px;">
    <p>Welcome to your mentor portal. Startup matches will appear here.</p>
  </div>
</div>
```

- [ ] **Step 2: Update app/views/startup_requests/_form.html.erb**

Replace the entire file:

```erb
<%= form_with model: startup_request do |f| %>
  <% if startup_request.errors.any? %>
    <div class="form-errors">
      <% startup_request.errors.full_messages.each do |msg| %>
        <p><%= msg %></p>
      <% end %>
    </div>
  <% end %>

  <p class="eyebrow" style="margin-bottom:20px;"><%= t("startup_requests.form.basic_info") %></p>

  <div class="form-group">
    <%= f.label :name, t("startup_requests.form.name") %>
    <%= f.text_field :name %>
  </div>
  <div class="form-group">
    <%= f.label :site, t("startup_requests.form.site") %>
    <%= f.text_field :site %>
  </div>
  <div class="form-group">
    <%= f.label :description, t("startup_requests.form.description") %>
    <%= f.text_area :description %>
  </div>
  <div class="form-group">
    <%= f.label :industry, t("startup_requests.form.industry") %>
    <%= f.select :industry,
        StartupRequest.industries.keys.map { |k| [t("enums.industry.#{k}"), k] },
        { include_blank: true } %>
  </div>
  <div class="form-group">
    <%= f.label :stage, t("startup_requests.form.stage") %>
    <%= f.select :stage,
        StartupRequest.stages.keys.map { |k| [t("enums.stage.#{k}"), k] },
        { include_blank: true } %>
  </div>

  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.team") %></p>

  <div class="form-group">
    <%= f.label :team_users, t("startup_requests.form.team_users") %>
    <%= f.text_area :team_users %>
  </div>

  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.investment") %></p>

  <div class="form-group">
    <%= f.label :round, t("startup_requests.form.round") %>
    <%= f.text_field :round %>
  </div>
  <div class="form-group">
    <%= f.label :assessment, t("startup_requests.form.assessment") %>
    <%= f.text_field :assessment %>
  </div>
  <div class="form-group">
    <%= f.label :goal, t("startup_requests.form.goal") %>
    <%= f.text_field :goal %>
  </div>

  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.metrics") %></p>

  <div class="form-group">
    <%= f.label :mrr, t("startup_requests.form.mrr") %>
    <%= f.text_field :mrr %>
  </div>
  <div class="form-group">
    <%= f.label :clients_count, t("startup_requests.form.clients_count") %>
    <%= f.text_field :clients_count %>
  </div>
  <div class="form-group">
    <%= f.label :main_question, t("startup_requests.form.main_question") %>
    <%= f.text_area :main_question %>
  </div>

  <div class="flex gap-12 mt-24 flex-wrap">
    <%= f.submit t("startup_requests.form.save"), class: "btn btn-ghost" %>
    <% if startup_request.persisted? %>
      <%= hidden_field_tag :startup_request_id, startup_request.id %>
      <%= button_tag t("startup_requests.form.send"),
          type: "submit",
          formaction: startups_path,
          formmethod: "post",
          class: "btn btn-primary" %>
    <% else %>
      <%= button_tag t("startup_requests.form.send"),
          type: "submit",
          disabled: true,
          class: "btn btn-primary" %>
    <% end %>
  </div>
<% end %>
```

- [ ] **Step 3: Update app/views/startup_requests/new.html.erb**

Replace the entire file (adds page wrapper for standalone access; turbo frame still works for home page lazy-load):

```erb
<%= turbo_frame_tag :startup_request do %>
  <div class="page-wrapper">
    <%= render "startup_requests/form", startup_request: @startup_request %>
  </div>
<% end %>
```

- [ ] **Step 4: Update app/views/startup_requests/edit.html.erb**

Replace the entire file:

```erb
<div class="page-wrapper">
  <div class="mb-24">
    <p class="eyebrow">Startup Request</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;"><%= t("startup_requests.edit.title") %></h1>
  </div>
  <%= render "startup_requests/form", startup_request: @startup_request %>
</div>
```

- [ ] **Step 5: Commit**

```bash
git add app/views/mentor/dashboards/show.html.erb \
        app/views/startup_requests/_form.html.erb \
        app/views/startup_requests/new.html.erb \
        app/views/startup_requests/edit.html.erb
git commit -m "feat: style mentor dashboard and startup request views"
```

---

### Task 13: Update home view — hero section with startup request form

**Files:**
- Modify: `app/views/home/show.html.erb`

- [ ] **Step 1: Update app/views/home/show.html.erb**

Replace the entire file:

```erb
<div style="padding: 108px 32px 72px; max-width: 1100px; margin: 0 auto; text-align: center;">
  <div style="display:inline-flex; align-items:center; gap:8px; background:var(--white); border:1px solid var(--border); border-radius:var(--radius-pill); padding:5px 14px 5px 10px; font-size:12px; font-weight:500; color:var(--text-2); margin-bottom:36px;">
    <span style="width:6px;height:6px;border-radius:50%;background:var(--accent);flex-shrink:0;"></span>
    Принимаем заявки от стартапов
  </div>

  <h1>BrainBox <span class="blue">VC</span></h1>
  <p class="hero-sub">Венчурный фонд, который инвестирует в людей — и подбирает ментора под каждый стартап индивидуально.</p>

  <div style="display:flex; gap:12px; justify-content:center; flex-wrap:wrap; margin-bottom:72px;">
    <%= link_to "Подать заявку →", new_startup_request_path, class: "btn btn-primary btn-lg" %>
    <%= link_to "Стать ментором", mentor_path, class: "btn btn-ghost btn-lg" %>
  </div>
</div>

<div style="background:var(--white); border-top:1px solid var(--border); border-bottom:1px solid var(--border); padding:32px;">
  <%= turbo_frame_tag :startup_request, src: new_startup_request_path %>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/home/show.html.erb
git commit -m "feat: style home view with hero section"
```

---

### Task 14: Smoke test — start server and verify all pages render

- [ ] **Step 1: Start the Rails server**

```bash
bin/rails server
```

- [ ] **Step 2: Check each page in the browser**

Open `http://localhost:3000` and verify:

| URL | Expected |
|-----|----------|
| `/` | Warm off-white bg, fixed frosted nav, hero with blue heading, two CTA buttons |
| `/login` | Centered card with email + password fields, blue "Sign in" button |
| `/auth/magic_links/new` | Same card style as login |
| `/mentors/new` or `/mentor` | Centered form card with three fields |
| `/partner/dashboard` (logged in as partner) | Page wrapper, eyebrow label, card links |
| `/partner/startups` | Card grid |
| Any form | Labels above inputs, focus ring in accent-muted, `.form-group` spacing |

- [ ] **Step 3: Check fonts loaded**

In browser DevTools → Network → filter "fonts.gstatic.com" — Onest and Geologica woff2 files should appear in the network tab.

- [ ] **Step 4: Check mobile nav**

Resize browser to < 768px — nav links should disappear, only logo and action buttons visible.
