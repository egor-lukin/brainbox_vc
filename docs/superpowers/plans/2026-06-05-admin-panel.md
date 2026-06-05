# Admin Panel Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a read-only admin panel under `/admin` with dashboard stats, startup request browser, and AI chat browser, accessible only to users with the new `admin` role.

**Architecture:** Add `admin` to the existing `User.role` string enum (no migration needed — SQLite has no DB-level check constraint). Mirror the `partner` namespace pattern: `Admin::BaseController` enforces the role, an `admin` layout clones the partner nav, and four controllers/views handle dashboard, requests, and chats.

**Tech Stack:** Rails 8, RSpec request specs, FactoryBot, existing CSS classes (stats-grid, card, card-grid, tag, flex/gap utilities).

---

## File Map

**New files:**
- `app/controllers/admin/base_controller.rb`
- `app/controllers/admin/dashboards_controller.rb`
- `app/controllers/admin/startup_requests_controller.rb`
- `app/controllers/admin/chats_controller.rb`
- `app/views/layouts/admin.html.erb`
- `app/views/admin/dashboards/show.html.erb`
- `app/views/admin/startup_requests/index.html.erb`
- `app/views/admin/startup_requests/show.html.erb`
- `app/views/admin/chats/index.html.erb`
- `app/views/admin/chats/show.html.erb`
- `spec/controllers/admin/dashboards_spec.rb`
- `spec/controllers/admin/startup_requests_spec.rb`
- `spec/controllers/admin/chats_spec.rb`
- `spec/factories/ai/chats.rb`
- `spec/factories/ai/messages.rb`

**Modified files:**
- `app/models/user.rb` — add `admin` to role enum
- `spec/factories/users.rb` — add `:admin` trait
- `config/routes.rb` — add admin namespace

---

### Task 1: Add `admin` role to User model

**Files:**
- Modify: `app/models/user.rb`
- Modify: `spec/factories/users.rb`
- Test: `spec/models/user_spec.rb`

- [ ] **Step 1: Write the failing test**

Open `spec/models/user_spec.rb` and add inside the existing `RSpec.describe User` block:

```ruby
describe "roles" do
  it "allows admin role" do
    user = build(:user, :admin)
    expect(user.admin?).to be true
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
bundle exec rspec spec/models/user_spec.rb --format documentation
```

Expected: FAIL — `undefined method 'admin?' for User`

- [ ] **Step 3: Add `admin` to the role enum in `app/models/user.rb`**

Find this line:
```ruby
enum :role, { founder: "founder", independent_mentor: "independent_mentor", partner_mentor: "partner_mentor" }
```

Replace with:
```ruby
enum :role, { founder: "founder", independent_mentor: "independent_mentor", partner_mentor: "partner_mentor", admin: "admin" }
```

- [ ] **Step 4: Add `:admin` trait to `spec/factories/users.rb`**

Add after the existing `:partner_mentor` trait:

```ruby
trait :admin do
  role { :admin }
  first_name { "Admin" }
  last_name { "User" }
end
```

- [ ] **Step 5: Run test to verify it passes**

```bash
bundle exec rspec spec/models/user_spec.rb --format documentation
```

Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add app/models/user.rb spec/factories/users.rb spec/models/user_spec.rb
git commit -m "feat: add admin role to User"
```

---

### Task 2: Add admin routes and base controller

**Files:**
- Modify: `config/routes.rb`
- Create: `app/controllers/admin/base_controller.rb`

- [ ] **Step 1: Add admin namespace to `config/routes.rb`**

Add after the `namespace :mentor` block:

```ruby
namespace :admin do
  resource :dashboard, only: [:show]
  resources :startup_requests, only: [:index, :show]
  resources :chats, only: [:index, :show]
end
```

- [ ] **Step 2: Create `app/controllers/admin/base_controller.rb`**

```ruby
class Admin::BaseController < ApplicationController
  before_action :require_admin!

  layout "admin"

  private

  def require_admin!
    redirect_to root_path unless Current.session.user.admin?
  end
end
```

- [ ] **Step 3: Verify routes are registered**

```bash
bundle exec rails routes | grep admin
```

Expected output includes:
```
admin_dashboard GET    /admin/dashboard(.:format)               admin/dashboards#show
admin_startup_requests GET    /admin/startup_requests(.:format)        admin/startup_requests#index
admin_startup_request  GET    /admin/startup_requests/:id(.:format)    admin/startup_requests#show
admin_chats    GET    /admin/chats(.:format)                    admin/chats#index
admin_chat     GET    /admin/chats/:id(.:format)                admin/chats#show
```

- [ ] **Step 4: Commit**

```bash
git add config/routes.rb app/controllers/admin/base_controller.rb
git commit -m "feat: add admin namespace routes and base controller"
```

---

### Task 3: Admin layout

**Files:**
- Create: `app/views/layouts/admin.html.erb`

- [ ] **Step 1: Create `app/views/layouts/admin.html.erb`**

```erb
<!DOCTYPE html>
<html>
  <head>
    <title><%= content_for(:title) || "Brainbox VC Admin" %></title>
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
          BrainBox <span class="accent">VC</span> <span style="font-size:11px;color:var(--text-3)">admin</span>
        <% end %>
        <div class="nav-spacer"></div>
        <div class="nav-links">
          <%= link_to "Dashboard", admin_dashboard_path, class: "nav-link" %>
          <%= link_to "Requests", admin_startup_requests_path, class: "nav-link" %>
          <%= link_to "Chats", admin_chats_path, class: "nav-link" %>
          <%= button_to "Logout", session_path, method: :delete, class: "btn btn-ghost", form: { style: "display:inline" } %>
        </div>
      </nav>
    </header>
    <div class="page-wrapper">
      <% if content_for?(:page_title) %>
        <div class="flex items-center justify-between mb-32 flex-wrap gap-16">
          <div>
            <a href="javascript:history.back()" class="back-link">← Back</a>
            <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;"><%= yield :page_title %></h1>
          </div>
          <%= yield :header_actions %>
        </div>
      <% end %>

      <%= yield %>
    </div>
  </body>
</html>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/layouts/admin.html.erb
git commit -m "feat: add admin layout"
```

---

### Task 4: Dashboard controller and view

**Files:**
- Create: `app/controllers/admin/dashboards_controller.rb`
- Create: `app/views/admin/dashboards/show.html.erb`
- Test: `spec/controllers/admin/dashboards_spec.rb`

- [ ] **Step 1: Write the failing test**

Create `spec/controllers/admin/dashboards_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Admin::Dashboards", type: :request do
  describe "GET /admin/dashboard" do
    context "when not authenticated" do
      it "redirects to root" do
        get admin_dashboard_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as non-admin" do
      let(:user) { create(:user, :partner_mentor) }

      it "redirects to root" do
        sign_in(user)
        get admin_dashboard_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as admin" do
      let(:admin) { create(:user, :admin) }

      it "returns 200" do
        sign_in(admin)
        get admin_dashboard_path
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
bundle exec rspec spec/controllers/admin/dashboards_spec.rb --format documentation
```

Expected: FAIL — `uninitialized constant Admin::DashboardsController`

- [ ] **Step 3: Create `app/controllers/admin/dashboards_controller.rb`**

```ruby
class Admin::DashboardsController < Admin::BaseController
  def show
    @token_spent = Ai::Chat.includes(:ai_messages).sum { |c| c.cost.total }
    @new_requests = StartupRequest.count
  end
end
```

- [ ] **Step 4: Create `app/views/admin/dashboards/show.html.erb`**

```erb
<% content_for :page_title, "Dashboard" %>

<div class="stats-grid">
  <div class="stat">
    <div class="stat-num"><%= number_with_delimiter(@token_spent) %></div>
    <div class="stat-label">Token Spent</div>
  </div>
  <div class="stat">
    <div class="stat-num"><%= @new_requests %></div>
    <div class="stat-label">New Requests</div>
  </div>
</div>
```

- [ ] **Step 5: Run test to verify it passes**

```bash
bundle exec rspec spec/controllers/admin/dashboards_spec.rb --format documentation
```

Expected: PASS (3 examples)

- [ ] **Step 6: Commit**

```bash
git add app/controllers/admin/dashboards_controller.rb app/views/admin/dashboards/show.html.erb spec/controllers/admin/dashboards_spec.rb
git commit -m "feat: add admin dashboard with token and request stats"
```

---

### Task 5: Startup Requests controller and views

**Files:**
- Create: `app/controllers/admin/startup_requests_controller.rb`
- Create: `app/views/admin/startup_requests/index.html.erb`
- Create: `app/views/admin/startup_requests/show.html.erb`
- Test: `spec/controllers/admin/startup_requests_spec.rb`

- [ ] **Step 1: Write the failing test**

Create `spec/controllers/admin/startup_requests_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Admin::StartupRequests", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:startup_request) { create(:startup_request, :with_all_fields) }

  describe "GET /admin/startup_requests" do
    context "when not authenticated" do
      it "redirects to root" do
        get admin_startup_requests_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_startup_requests_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "GET /admin/startup_requests/:id" do
    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_startup_request_path(startup_request)
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
bundle exec rspec spec/controllers/admin/startup_requests_spec.rb --format documentation
```

Expected: FAIL — `uninitialized constant Admin::StartupRequestsController`

- [ ] **Step 3: Create `app/controllers/admin/startup_requests_controller.rb`**

```ruby
class Admin::StartupRequestsController < Admin::BaseController
  def index
    @startup_requests = StartupRequest.all
  end

  def show
    @startup_request = StartupRequest.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
```

- [ ] **Step 4: Create `app/views/admin/startup_requests/index.html.erb`**

```erb
<% content_for :page_title, "Startup Requests" %>

<div class="card-grid">
  <% @startup_requests.each do |req| %>
    <%= link_to admin_startup_request_path(req), style: "text-decoration:none" do %>
      <div class="card">
        <div class="flex items-center justify-between mb-8">
          <strong><%= req.name %></strong>
          <span class="tag tag-<%= req.status == 'sent' ? 'green' : 'grey' %>"><%= req.status.humanize %></span>
        </div>
        <div class="tags">
          <span class="tag tag-blue"><%= req.industry&.humanize %></span>
          <span class="tag tag-grey"><%= req.stage&.humanize %></span>
        </div>
        <p class="hint mt-8"><%= req.created_at.strftime("%b %d, %Y") %></p>
      </div>
    <% end %>
  <% end %>
</div>
```

- [ ] **Step 5: Create `app/views/admin/startup_requests/show.html.erb`**

```erb
<% content_for :page_title, @startup_request.name %>

<div class="card flex-col gap-16">
  <div class="flex gap-8 flex-wrap">
    <span class="tag tag-blue"><%= @startup_request.industry&.humanize %></span>
    <span class="tag tag-grey"><%= @startup_request.stage&.humanize %></span>
    <span class="tag tag-<%= @startup_request.status == 'sent' ? 'green' : 'grey' %>"><%= @startup_request.status.humanize %></span>
  </div>

  <% if @startup_request.description.present? %>
    <p class="mentor-role"><%= @startup_request.description %></p>
  <% end %>

  <div class="flex flex-col gap-12">
    <% if @startup_request.goal.present? %>
      <div>
        <p class="eyebrow">Goal</p>
        <p class="hint"><%= @startup_request.goal %></p>
      </div>
    <% end %>
    <% if @startup_request.main_question.present? %>
      <div>
        <p class="eyebrow">Main Question</p>
        <p class="hint"><%= @startup_request.main_question %></p>
      </div>
    <% end %>
    <% if @startup_request.assessment.present? %>
      <div>
        <p class="eyebrow">Assessment</p>
        <p class="hint"><%= @startup_request.assessment %></p>
      </div>
    <% end %>
    <% if @startup_request.team_users.present? %>
      <div>
        <p class="eyebrow">Team</p>
        <p class="hint"><%= @startup_request.team_users %></p>
      </div>
    <% end %>
  </div>

  <div class="card-footer">
    <div class="flex gap-16 flex-wrap">
      <% if @startup_request.mrr.present? %>
        <span class="hint">MRR: <strong><%= @startup_request.mrr %></strong></span>
      <% end %>
      <% if @startup_request.clients_count.present? %>
        <span class="hint">Clients: <strong><%= @startup_request.clients_count %></strong></span>
      <% end %>
      <% if @startup_request.round.present? %>
        <span class="hint">Round: <strong><%= @startup_request.round %></strong></span>
      <% end %>
    </div>
    <% if @startup_request.site.present? %>
      <%= link_to @startup_request.site, @startup_request.site, class: "btn btn-ghost", target: "_blank", rel: "noopener" %>
    <% end %>
  </div>
</div>
```

- [ ] **Step 6: Run test to verify it passes**

```bash
bundle exec rspec spec/controllers/admin/startup_requests_spec.rb --format documentation
```

Expected: PASS (3 examples)

- [ ] **Step 7: Commit**

```bash
git add app/controllers/admin/startup_requests_controller.rb app/views/admin/startup_requests/ spec/controllers/admin/startup_requests_spec.rb
git commit -m "feat: add admin startup requests index and show"
```

---

### Task 6: AI Chats controller and views

**Files:**
- Create: `app/controllers/admin/chats_controller.rb`
- Create: `app/views/admin/chats/index.html.erb`
- Create: `app/views/admin/chats/show.html.erb`
- Create: `spec/factories/ai/chats.rb`
- Create: `spec/factories/ai/messages.rb`
- Test: `spec/controllers/admin/chats_spec.rb`

- [ ] **Step 1: Create `spec/factories/ai/chats.rb`**

```ruby
FactoryBot.define do
  factory :ai_chat, class: "Ai::Chat" do
    agent_type { "matcher_agent" }
    association :ai_model, factory: :ai_model
  end
end
```

- [ ] **Step 2: Create `spec/factories/ai/messages.rb`**

```ruby
FactoryBot.define do
  factory :ai_message, class: "Ai::Message" do
    role { "user" }
    content { "Hello" }
    input_tokens { 10 }
    output_tokens { 20 }
    association :ai_chat, factory: :ai_chat
    association :ai_model, factory: :ai_model
  end
end
```

- [ ] **Step 3: Write the failing test**

Create `spec/controllers/admin/chats_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Admin::Chats", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:chat) { create(:ai_chat) }

  describe "GET /admin/chats" do
    context "when not authenticated" do
      it "redirects to root" do
        get admin_chats_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_chats_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "GET /admin/chats/:id" do
    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_chat_path(chat)
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
```

- [ ] **Step 4: Run test to verify it fails**

```bash
bundle exec rspec spec/controllers/admin/chats_spec.rb --format documentation
```

Expected: FAIL — `uninitialized constant Admin::ChatsController`

- [ ] **Step 5: Create `app/controllers/admin/chats_controller.rb`**

```ruby
class Admin::ChatsController < Admin::BaseController
  def index
    @chats = Ai::Chat.includes(:ai_messages).all
  end

  def show
    @chat = Ai::Chat.includes(:ai_messages).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
```

- [ ] **Step 6: Create `app/views/admin/chats/index.html.erb`**

```erb
<% content_for :page_title, "AI Chats" %>

<div class="flex flex-col gap-12">
  <% @chats.each do |chat| %>
    <%= link_to admin_chat_path(chat), style: "text-decoration:none" do %>
      <div class="card flex items-center justify-between gap-16">
        <div>
          <strong><%= chat.agent_type.humanize %></strong>
          <p class="hint mt-4"><%= chat.created_at.strftime("%b %d, %Y %H:%M") %></p>
        </div>
        <div class="flex gap-16 flex-wrap">
          <span class="hint"><%= chat.ai_messages.size %> messages</span>
          <span class="hint">Cost: <strong><%= chat.cost.total %></strong></span>
        </div>
      </div>
    <% end %>
  <% end %>
</div>
```

- [ ] **Step 7: Create `app/views/admin/chats/show.html.erb`**

```erb
<% content_for :page_title, @chat.agent_type.humanize %>

<div class="card mb-24">
  <div class="flex gap-16 flex-wrap">
    <span class="hint">Agent: <strong><%= @chat.agent_type.humanize %></strong></span>
    <span class="hint">Created: <strong><%= @chat.created_at.strftime("%b %d, %Y %H:%M") %></strong></span>
    <span class="hint">Total cost: <strong><%= @chat.cost.total %></strong></span>
    <span class="hint">Messages: <strong><%= @chat.ai_messages.size %></strong></span>
  </div>
</div>

<div class="flex flex-col gap-12">
  <% @chat.ai_messages.each do |message| %>
    <div class="card">
      <div class="flex items-center justify-between mb-8">
        <span class="tag tag-<%= message.role == 'assistant' ? 'blue' : 'grey' %>"><%= message.role.capitalize %></span>
        <div class="flex gap-16">
          <% if message.input_tokens.present? %>
            <span class="hint">In: <%= message.input_tokens %></span>
          <% end %>
          <% if message.output_tokens.present? %>
            <span class="hint">Out: <%= message.output_tokens %></span>
          <% end %>
        </div>
      </div>
      <p class="hint"><%= message.content %></p>
    </div>
  <% end %>
</div>
```

- [ ] **Step 8: Run test to verify it passes**

```bash
bundle exec rspec spec/controllers/admin/chats_spec.rb --format documentation
```

Expected: PASS (3 examples)

- [ ] **Step 9: Commit**

```bash
git add app/controllers/admin/chats_controller.rb app/views/admin/chats/ spec/controllers/admin/chats_spec.rb spec/factories/ai/chats.rb spec/factories/ai/messages.rb
git commit -m "feat: add admin chats index and show with messages"
```

---

### Task 7: Full test suite

- [ ] **Step 1: Run the full spec suite**

```bash
bundle exec rspec --format documentation
```

Expected: All examples pass, 0 failures

- [ ] **Step 2: If any failures, fix them before continuing**

- [ ] **Step 3: Commit if any fixes were made**

```bash
git add -p
git commit -m "fix: resolve any spec failures after admin panel integration"
```
