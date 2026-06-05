# Hotwire Real-Time Monthly Updates

**Date:** 2026-06-05
**Branch:** feat/improve-monthly-update-flow

## Goal

When a user is on the monthly updates index or show page, the UI updates live as the background AI workflow progresses — no page refresh required.

## Scope

- Real-time card updates on the index page
- Real-time content updates on the show page
- Create action keeps its existing redirect-to-index flow unchanged
- No changes to the workflow job, controller, or routing

## Data Flow

The `MonthlyUpdateSummarizationWorkflow` already calls `update!` at three points:

1. `status: :agent_processing_started` — job begins
2. AI fields populated (`ai_summary`, `ai_hypothesys`, `ai_risks`, etc.)
3. `status: :agent_processing_completed` (or `agent_processing_failed`) — job ends

Each `update!` triggers `after_update_commit` on the model, which broadcasts a `replace` to the record's named channel. The index page subscribes to each visible record's channel via `turbo_stream_from`. Turbo replaces only the affected card's DOM element in-place.

Transport: Solid Cable (already in Gemfile, no extra config).

## View Structure

### New partial: `app/views/partner/monthly_updates/_short_monthly_update.html.erb`

Extracted from the current inline loop in `index.html.erb`. Renders two states:

- **Skeleton** — when status is `created` or `agent_processing_started`: animated placeholder bars where summary and stat counts would appear
- **Loaded** — when status is `agent_processing_completed` or `agent_processing_failed`: existing card content unchanged

The partial's outermost element has `id: dom_id(monthly_update)` so Turbo knows which DOM node to replace. It also contains `turbo_stream_from monthly_update` so each card self-subscribes to its own broadcast channel.

### Updated: `app/views/partner/monthly_updates/index.html.erb`

Loop body replaced with `render partial: "short_monthly_update", collection: @monthly_updates`.

### New partial: `app/views/partner/monthly_updates/_monthly_update.html.erb`

Wraps the dynamic portion of the show page: the status badge row and the entire two-column layout (sidebar nav + right content sections). Renders two states:

- **Skeleton** — when status is `created` or `agent_processing_started`: status badge shown, content sections replaced with animated placeholder blocks, sidebar nav empty
- **Loaded** — when status is `agent_processing_completed` or `agent_processing_failed`: existing show content unchanged

The partial's outermost element has `id: dom_id(monthly_update, :show_content)`.

### Updated: `app/views/partner/monthly_updates/show.html.erb`

- Adds `turbo_stream_from @monthly_update, :show` subscription at the top
- Extracts the dynamic content into `render "monthly_update", monthly_update: @monthly_update`
- The static header (page title, back button) stays outside the partial

## Model Changes

`app/models/monthly_update.rb` gains one callback broadcasting to two targets:

```ruby
after_update_commit do
  broadcast_replace_to self,
    partial: "partner/monthly_updates/short_monthly_update",
    locals: { monthly_update: self }
  broadcast_replace_to [self, :show],
    target: dom_id(self, :show_content),
    partial: "partner/monthly_updates/monthly_update",
    locals: { monthly_update: self }
end
```

- First broadcast — updates index cards, renders `_short_monthly_update.html.erb`
- Second broadcast — updates the show page content, renders `_monthly_update.html.erb`

## What Does Not Change

- `Partner::MonthlyUpdatesController` — create still redirects to index
- `MonthlyUpdateSummarizationWorkflow` and its job — no broadcast calls added
- Routes, CSS, static page headers
