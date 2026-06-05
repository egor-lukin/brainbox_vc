# Admin Panel — Design Spec
Date: 2026-06-05

## Overview

Add a basic admin panel under the `/admin` namespace. Admins are a new role in the existing `User.role` enum. The panel provides read-only views of startup requests and AI chats, plus a dashboard with key stats.

---

## Data Layer

### User model
Add `admin: "admin"` to the existing role enum:
```ruby
enum :role, { founder: "founder", independent_mentor: "independent_mentor", partner_mentor: "partner_mentor", admin: "admin" }
```
One migration required to make the new value available. No other model changes.

### Ai::Chat#cost
`ruby_llm` already provides `chat.cost.total` — no custom method needed.

Dashboard stat: `Ai::Chat.all.sum { |c| c.cost.total }`

---

## Routes

```ruby
namespace :admin do
  resource :dashboard, only: [:show]
  resources :startup_requests, only: [:index, :show]
  resources :chats, only: [:index, :show]
end
```

---

## Controllers

### `Admin::BaseController`
- Inherits from `ApplicationController`
- `before_action :require_admin!` — redirects to `root_path` unless `Current.session.user.admin?`
- `layout "admin"`

### `Admin::DashboardsController#show`
- `@token_spent = Ai::Chat.includes(:ai_messages).sum { |c| c.cost.total }`
- `@new_requests = StartupRequest.count`

### `Admin::StartupRequestsController`
- `#index` — `@startup_requests = StartupRequest.all`
- `#show` — `@startup_request = StartupRequest.find(params[:id])`

### `Admin::ChatsController`
- `#index` — `@chats = Ai::Chat.includes(:ai_messages).all`
- `#show` — `@chat = Ai::Chat.includes(:ai_messages).find(params[:id])`

---

## Views & Layout

### Admin layout (`app/views/layouts/admin.html.erb`)
Copied from `partner.html.erb`. Nav links:
- Dashboard → `admin_dashboard_path`
- Requests → `admin_startup_requests_path`
- Chats → `admin_chats_path`

### Dashboard (`admin/dashboards/show.html.erb`)
Two stat cards using existing `.stats-grid` / `.stat` / `.stat-num` / `.stat-label` classes:
- "Token Spent" — `@token_spent`
- "New Requests" — `@new_requests`

### Startup Requests index
`.card-grid` of `.card` per request — short info: name, industry (`.tag .tag-blue`), stage, status.

### Startup Request show
Single `.card` with all fields: name, site, description, industry, stage, status, plus all `request_data` store accessors (team_users, round, assessment, goal, mrr, clients_count, main_question). Uses flex/gap utilities for layout.

### Chats index
List of `.card` per chat — agent_type, created_at, `chat.cost.total`.

### Chats show
Chat header `.card` + messages in `.flex.flex-col.gap-12`. Each message: role, content, input_tokens, output_tokens.

---

## What's explicitly out of scope
- Write/edit/delete actions on any resource
- User management UI
- Authentication changes (admin users are seeded manually or via Rails console)
