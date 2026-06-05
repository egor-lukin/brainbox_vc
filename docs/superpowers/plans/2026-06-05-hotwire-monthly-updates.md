# Hotwire Real-Time Monthly Updates Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add live Turbo Stream broadcasts to monthly update index cards and show page so the UI updates automatically as the AI workflow processes in the background.

**Architecture:** Each `MonthlyUpdate` broadcasts two `replace` actions on every `update!`: one targeting the index card partial (`_short_monthly_update`), one targeting the show page content partial (`_monthly_update`). Both pages subscribe via `turbo_stream_from` and show skeleton placeholders while processing is in progress.

**Tech Stack:** Rails 7+, turbo-rails, Hotwire Turbo Streams, Solid Cable (production), test ActionCable adapter (test env)

---

## File Map

| Action | Path |
|--------|------|
| Modify | `app/assets/stylesheets/components.css` |
| Create | `app/views/partner/monthly_updates/_short_monthly_update.html.erb` |
| Modify | `app/views/partner/monthly_updates/index.html.erb` |
| Create | `app/views/partner/monthly_updates/_monthly_update.html.erb` |
| Modify | `app/views/partner/monthly_updates/show.html.erb` |
| Modify | `app/models/monthly_update.rb` |
| Modify | `spec/models/monthly_update_spec.rb` |

---

## Task 1: Add skeleton shimmer CSS

**Files:**
- Modify: `app/assets/stylesheets/components.css`

- [ ] **Step 1: Add skeleton styles at the end of components.css**

Append to `app/assets/stylesheets/components.css`:

```css
/* ── SKELETON ── */
@keyframes skeleton-shimmer {
  0%   { background-position: -400px 0; }
  100% { background-position:  400px 0; }
}
.skeleton-line {
  border-radius: var(--radius);
  background: linear-gradient(90deg, var(--border) 25%, var(--bg) 50%, var(--border) 75%);
  background-size: 800px 100%;
  animation: skeleton-shimmer 1.5s infinite linear;
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/components.css
git commit -m "feat: add skeleton shimmer CSS for loading states"
```

---

## Task 2: Create `_short_monthly_update.html.erb` (index card partial)

**Files:**
- Create: `app/views/partner/monthly_updates/_short_monthly_update.html.erb`

This partial is rendered per-record in the index list. It self-subscribes to the record's broadcast channel via `turbo_stream_from` and shows a skeleton when processing.

- [ ] **Step 1: Create the partial**

Create `app/views/partner/monthly_updates/_short_monthly_update.html.erb`:

```erb
<% processing = monthly_update.created? || monthly_update.agent_processing_started? %>
<% status_class = case monthly_update.status
   when "agent_processing_completed" then "tag-green"
   when "agent_processing_started"   then "tag-blue"
   else                                   "tag-grey"
   end %>

<div id="<%= dom_id(monthly_update) %>" class="card" style="display:flex; flex-direction:column;">
  <%= turbo_stream_from monthly_update %>

  <div class="flex items-center justify-between mb-12">
    <span class="tag <%= status_class %>"><%= monthly_update.status.humanize %></span>
    <span style="font-size:12px; color:var(--text-3);"><%= monthly_update.created_at.strftime("%B %d, %Y") %></span>
  </div>

  <% if processing %>
    <div class="skeleton-line" style="width:100%; height:14px; margin-bottom:6px;"></div>
    <div class="skeleton-line" style="width:70%; height:14px;"></div>
    <div style="flex:1;"></div>
    <div style="margin-top:16px;">
      <div class="flex items-center justify-between gap-12">
        <div class="flex items-center gap-12">
          <div class="skeleton-line" style="width:80px; height:12px;"></div>
          <div class="skeleton-line" style="width:60px; height:12px;"></div>
        </div>
        <div class="skeleton-line" style="width:80px; height:34px; border-radius:var(--radius-pill);"></div>
      </div>
    </div>
  <% else %>
    <% completed = monthly_update.agent_processing_completed? %>
    <% hyp_count   = completed ? Array(monthly_update.ai_hypothesys).compact.reject(&:blank?).size : 0 %>
    <% risk_count  = completed ? Array(monthly_update.ai_risks).compact.reject(&:blank?).size : 0 %>
    <% step_count  = completed ? Array(monthly_update.ai_next_steps).compact.reject(&:blank?).size : 0 %>
    <% req_count   = completed ? Array(monthly_update.ai_requests).compact.reject(&:blank?).size : 0 %>
    <% mentor_count = completed ? monthly_update.mentor_suggestions.size : 0 %>
    <% has_stats = hyp_count > 0 || risk_count > 0 || step_count > 0 || req_count > 0 || mentor_count > 0 %>

    <% if monthly_update.ai_summary.present? %>
      <p style="font-size:14px; display:-webkit-box; -webkit-box-orient:vertical; -webkit-line-clamp:2; overflow:hidden; margin-bottom:0;"><%= monthly_update.ai_summary %></p>
    <% end %>

    <% if has_stats %>
      <hr style="border:none; border-top:1px solid var(--border); margin:16px 0 12px;">
    <% else %>
      <div style="flex:1;"></div>
    <% end %>

    <div class="flex items-center justify-between gap-12" style="margin-top:<%= has_stats ? '0' : '16px' %>;">
      <div class="flex items-center gap-12 flex-wrap">
        <% if hyp_count > 0 %>
          <span style="font-size:12px; color:var(--text-3);"><strong style="color:var(--text-2);"><%= hyp_count %></strong> Hypotheses</span>
        <% end %>
        <% if risk_count > 0 %>
          <span style="font-size:12px; color:var(--text-3);"><strong style="color:var(--text-2);"><%= risk_count %></strong> Risks</span>
        <% end %>
        <% if step_count > 0 %>
          <span style="font-size:12px; color:var(--text-3);"><strong style="color:var(--text-2);"><%= step_count %></strong> Next Steps</span>
        <% end %>
        <% if req_count > 0 %>
          <span style="font-size:12px; color:var(--text-3);"><strong style="color:var(--text-2);"><%= req_count %></strong> Requests</span>
        <% end %>
        <% if mentor_count > 0 %>
          <span style="font-size:12px; color:var(--text-3);"><strong style="color:var(--text-2);"><%= mentor_count %></strong> Suggested Mentors</span>
        <% end %>
      </div>
      <%= link_to "Open →", partner_startup_monthly_update_path(monthly_update.startup, monthly_update), class: "btn btn-primary" %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/partner/monthly_updates/_short_monthly_update.html.erb
git commit -m "feat: add _short_monthly_update partial with skeleton state"
```

---

## Task 3: Update `index.html.erb` to use the new partial

**Files:**
- Modify: `app/views/partner/monthly_updates/index.html.erb`

- [ ] **Step 1: Replace the inline loop body with a collection render**

In `app/views/partner/monthly_updates/index.html.erb`, replace the entire `<% @monthly_updates.each do |update| %>` block (lines 16–72) with:

```erb
<%= render partial: "short_monthly_update", collection: @monthly_updates, as: :monthly_update %>
```

The final file should be:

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
      <%= render partial: "short_monthly_update", collection: @monthly_updates, as: :monthly_update %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/partner/monthly_updates/index.html.erb
git commit -m "feat: refactor index to use _short_monthly_update partial"
```

---

## Task 4: Create `_monthly_update.html.erb` (show page content partial)

**Files:**
- Create: `app/views/partner/monthly_updates/_monthly_update.html.erb`

This partial wraps the dynamic portion of the show page. Its outermost element has `id: dom_id(monthly_update, :show_content)` — this is what Turbo targets when broadcasting a replace.

- [ ] **Step 1: Create the partial**

Create `app/views/partner/monthly_updates/_monthly_update.html.erb`:

```erb
<% processing = monthly_update.created? || monthly_update.agent_processing_started? %>
<% status_class = case monthly_update.status
   when "agent_processing_completed" then "tag-green"
   when "agent_processing_started"   then "tag-blue"
   else                                   "tag-grey"
   end %>

<div id="<%= dom_id(monthly_update, :show_content) %>">

  <div class="flex items-center gap-12 mb-32">
    <span class="tag <%= status_class %>"><%= monthly_update.status.humanize %></span>
    <span style="font-size:12px; color:var(--text-3);"><%= monthly_update.created_at.strftime("%B %d, %Y") %></span>
  </div>

  <% if processing %>
    <div style="display:flex; gap:32px; align-items:flex-start;">
      <div style="width:28%; min-width:180px;">
        <div class="card">
          <div class="skeleton-line" style="width:55%; height:11px; margin-bottom:14px;"></div>
          <div class="skeleton-line" style="width:80%; height:12px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:65%; height:12px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:70%; height:12px;"></div>
        </div>
      </div>
      <div style="flex:1;" class="flex flex-col gap-24">
        <div class="card">
          <div class="skeleton-line" style="width:30%; height:11px; margin-bottom:16px;"></div>
          <div class="skeleton-line" style="width:100%; height:14px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:90%; height:14px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:75%; height:14px;"></div>
        </div>
        <div class="card">
          <div class="skeleton-line" style="width:25%; height:11px; margin-bottom:16px;"></div>
          <div class="skeleton-line" style="width:100%; height:14px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:85%; height:14px;"></div>
        </div>
        <div class="card">
          <div class="skeleton-line" style="width:20%; height:11px; margin-bottom:16px;"></div>
          <div class="skeleton-line" style="width:95%; height:14px; margin-bottom:8px;"></div>
          <div class="skeleton-line" style="width:80%; height:14px;"></div>
        </div>
      </div>
    </div>
  <% else %>
    <% summary_present  = monthly_update.ai_summary.present? %>
    <% hypotheses       = Array(monthly_update.ai_hypothesys).compact.reject(&:blank?) %>
    <% risks            = Array(monthly_update.ai_risks).compact.reject(&:blank?) %>
    <% next_steps       = Array(monthly_update.ai_next_steps).compact.reject(&:blank?) %>
    <% requests         = Array(monthly_update.ai_requests).compact.reject(&:blank?) %>
    <% mentors_present  = monthly_update.mentor_suggestions.any? %>

    <div style="display:flex; gap:32px; align-items:flex-start;">

      <div style="width:28%; min-width:180px; position:sticky; top:80px;">
        <div class="card">
          <p class="eyebrow" style="margin-bottom:12px;">Contents</p>
          <nav class="section-nav">
            <% if summary_present %>
              <a href="#summary" class="section-nav-link">Summary</a>
            <% end %>
            <% if hypotheses.any? %>
              <a href="#hypothesis" class="section-nav-link">Hypothesis</a>
            <% end %>
            <% if risks.any? %>
              <a href="#risks" class="section-nav-link">Risks</a>
            <% end %>
            <% if next_steps.any? %>
              <a href="#next-steps" class="section-nav-link">Next Steps</a>
            <% end %>
            <% if requests.any? %>
              <a href="#requests" class="section-nav-link">Requests</a>
            <% end %>
            <% if mentors_present %>
              <a href="#mentors" class="section-nav-link">Suggested Mentors</a>
            <% end %>
          </nav>
        </div>
      </div>

      <div style="flex:1;" class="flex flex-col gap-24">

        <% if summary_present %>
          <div id="summary" class="card">
            <p class="eyebrow">Summary</p>
            <p><%= markdown(monthly_update.ai_summary) %></p>
          </div>
        <% end %>

        <% if hypotheses.any? %>
          <div id="hypothesis" class="card">
            <p class="eyebrow">Hypothesis</p>
            <ul class="content-list">
              <% hypotheses.each do |item| %>
                <li><%= item %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <% if risks.any? %>
          <div id="risks" class="card">
            <p class="eyebrow">Risks</p>
            <ul class="content-list">
              <% risks.each do |item| %>
                <li><%= item %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <% if next_steps.any? %>
          <div id="next-steps" class="card">
            <p class="eyebrow">Next Steps</p>
            <ul class="content-list">
              <% next_steps.each do |item| %>
                <li><%= item %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <% if requests.any? %>
          <div id="requests" class="card">
            <p class="eyebrow">Requests from Startup</p>
            <ul class="content-list">
              <% requests.each do |item| %>
                <li><%= item %></li>
              <% end %>
            </ul>
          </div>
        <% end %>

        <% if mentors_present %>
          <div id="mentors">
            <div class="flex items-center gap-12 mb-16">
              <p class="eyebrow" style="margin-bottom:0;">Suggested Mentors</p>
              <span class="tag tag-blue"><%= monthly_update.mentor_suggestions.count %></span>
            </div>
            <div class="mentors-grid">
              <% monthly_update.mentor_suggestions.includes(:mentor).each do |suggestion| %>
                <% mentor = suggestion.mentor %>
                <% mentor_name = [mentor.first_name, mentor.last_name].compact.join(" ").presence || mentor.email_address %>
                <% initials = [mentor.first_name&.first, mentor.last_name&.first].compact.join %>
                <div class="mentor-card">
                  <div class="avatar"><%= initials %></div>
                  <div style="flex:1; min-width:0;">
                    <div class="flex items-center justify-between gap-8 mb-4">
                      <p class="mentor-name" style="margin:0;"><%= mentor_name %></p>
                      <span class="tag <%= suggestion.score >= 70 ? 'tag-green' : 'tag-grey' %>">Score: <%= suggestion.score %></span>
                    </div>
                    <p class="mentor-role"><%= suggestion.explanation %></p>
                    <% if suggestion.hypotheses.present? %>
                      <p style="font-size:12px; color:var(--text-3); line-height:1.55; margin:0;"><%= suggestion.hypotheses %></p>
                    <% end %>
                  </div>
                </div>
              <% end %>
            </div>
          </div>
        <% end %>

      </div>
    </div>
  <% end %>

</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/partner/monthly_updates/_monthly_update.html.erb
git commit -m "feat: add _monthly_update partial with skeleton state for show page"
```

---

## Task 5: Update `show.html.erb` to subscribe and render the partial

**Files:**
- Modify: `app/views/partner/monthly_updates/show.html.erb`

- [ ] **Step 1: Replace show.html.erb**

Replace the entire contents of `app/views/partner/monthly_updates/show.html.erb` with:

```erb
<div class="page-wrapper">
  <div class="flex items-center justify-between mb-24 flex-wrap gap-16">
    <div>
      <p class="eyebrow">Monthly Updates</p>
      <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;"><%= @startup.name %></h1>
    </div>
    <%= link_to "Back", partner_startup_monthly_updates_path(@startup), class: "btn btn-primary" %>
  </div>

  <%= turbo_stream_from @monthly_update, :show %>
  <%= render "monthly_update", monthly_update: @monthly_update %>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/partner/monthly_updates/show.html.erb
git commit -m "feat: wire show page to turbo_stream_from and monthly_update partial"
```

---

## Task 6: Add broadcast callbacks to MonthlyUpdate model

**Files:**
- Modify: `app/models/monthly_update.rb`

- [ ] **Step 1: Add the after_update_commit callback**

Replace the contents of `app/models/monthly_update.rb` with:

```ruby
class MonthlyUpdate < ApplicationRecord
  belongs_to :startup
  has_many :mentor_suggestions, dependent: :destroy

  enum :status, {
    created: "created",
    agent_processing_started: "agent_processing_started",
    agent_processing_completed: "agent_processing_completed",
    agent_processing_failed: "agent_processing_failed"
  }, default: :created

  after_update_commit do
    broadcast_replace_to self,
      partial: "partner/monthly_updates/short_monthly_update",
      locals: { monthly_update: self }
    broadcast_replace_to [self, :show],
      target: dom_id(self, :show_content),
      partial: "partner/monthly_updates/monthly_update",
      locals: { monthly_update: self }
  end
end
```

- [ ] **Step 2: Commit**

```bash
git add app/models/monthly_update.rb
git commit -m "feat: broadcast replace on update for index card and show page"
```

---

## Task 7: Test model broadcasts

**Files:**
- Modify: `spec/models/monthly_update_spec.rb`

- [ ] **Step 1: Write failing broadcast tests**

Replace the contents of `spec/models/monthly_update_spec.rb` with:

```ruby
require 'rails_helper'

RSpec.describe MonthlyUpdate, type: :model do
  describe "associations" do
    it "belongs to startup" do
      association = MonthlyUpdate.reflect_on_association(:startup)
      expect(association.macro).to eq(:belongs_to)
    end

    it "has many mentor_suggestions" do
      association = MonthlyUpdate.reflect_on_association(:mentor_suggestions)
      expect(association.macro).to eq(:has_many)
    end
  end

  describe "status enum" do
    it "defaults to created" do
      expect(MonthlyUpdate.new.status).to eq("created")
    end

    it "has all expected statuses" do
      expect(MonthlyUpdate.statuses.keys).to match_array(
        %w[created agent_processing_started agent_processing_completed agent_processing_failed]
      )
    end
  end

  describe "broadcasts" do
    let(:monthly_update) { create(:monthly_update) }

    it "broadcasts index card replace on update" do
      expect {
        monthly_update.update!(status: :agent_processing_started)
      }.to have_broadcasted_to(monthly_update).from_channel(Turbo::StreamsChannel)
    end

    it "broadcasts show content replace on update" do
      expect {
        monthly_update.update!(status: :agent_processing_started)
      }.to have_broadcasted_to([monthly_update, :show]).from_channel(Turbo::StreamsChannel)
    end

    it "does not broadcast on create" do
      new_update = build(:monthly_update)
      expect {
        new_update.save!
      }.not_to have_broadcasted_to(new_update).from_channel(Turbo::StreamsChannel)
    end
  end
end
```

- [ ] **Step 2: Run tests to verify they fail before implementation**

```bash
bundle exec rspec spec/models/monthly_update_spec.rb --format documentation
```

Expected: `broadcasts index card replace on update` and `broadcasts show content replace on update` FAIL with something like `expected to have broadcasted...`

(If the model callback was added in Task 6 already, they should pass — skip this verify step and go to Step 3.)

- [ ] **Step 3: Run full model spec to confirm all tests pass**

```bash
bundle exec rspec spec/models/monthly_update_spec.rb --format documentation
```

Expected output:
```
MonthlyUpdate
  associations
    belongs to startup
    has many mentor_suggestions
  status enum
    defaults to created
    has all expected statuses
  broadcasts
    broadcasts index card replace on update
    broadcasts show content replace on update
    does not broadcast on create

7 examples, 0 failures
```

- [ ] **Step 4: Commit**

```bash
git add spec/models/monthly_update_spec.rb
git commit -m "test: add broadcast specs for MonthlyUpdate"
```

---

## Task 8: Run full test suite

- [ ] **Step 1: Run all specs**

```bash
bundle exec rspec --format progress
```

Expected: all green, 0 failures.

- [ ] **Step 2: If failures, fix and re-run before proceeding**
