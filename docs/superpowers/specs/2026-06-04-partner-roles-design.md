# Partner Roles Design

**Date:** 2026-06-04
**Branch:** feat/introduce-partner-roles

## Overview

Introduce a `partner_mentor` role and rename the existing `mentor` role to `independent_mentor`. Rename the current `mentor` namespace to `partner` (for `partner_mentor` users only) and create a new `mentor` namespace (for `independent_mentor` users) with a minimal dashboard.

---

## 1. Roles

### Changes to `User` model

```ruby
enum :role, {
  founder: "founder",
  independent_mentor: "independent_mentor",
  partner_mentor: "partner_mentor"
}
```

Validation updated to apply to both mentor roles:

```ruby
validates :first_name, :last_name, presence: true, if: -> { independent_mentor? || partner_mentor? }
```

### Database migration

Migration name: `rename_mentor_role_to_independent_mentor`

```ruby
def up
  User.where(role: "mentor").update_all(role: "independent_mentor")
end

def down
  User.where(role: "independent_mentor").update_all(role: "mentor")
end
```

### `MentorsController`

`#create` sets `@user.role = :independent_mentor` (was `:mentor`).

### `partner_mentor` creation

Out of scope for this PR. Will be handled via admin promotion in a follow-up PR.

---

## 2. `partner` namespace (renamed from `mentor`)

For `partner_mentor` users only.

### Controllers

| Old | New |
|-----|-----|
| `app/controllers/mentor/base_controller.rb` (`Mentor::BaseController`) | `app/controllers/partner/base_controller.rb` (`Partner::BaseController`) |
| `app/controllers/mentor/startups_controller.rb` (`Mentor::StartupsController`) | `app/controllers/partner/startups_controller.rb` (`Partner::StartupsController`) |
| `app/controllers/mentor/monthly_updates_controller.rb` (`Mentor::MonthlyUpdatesController`) | `app/controllers/partner/monthly_updates_controller.rb` (`Partner::MonthlyUpdatesController`) |

`Partner::BaseController` gate changes from `mentor?` to `partner_mentor?`.

`Partner::MonthlyUpdatesController#create` redirect updates from `mentor_startup_monthly_updates_path` to `partner_startup_monthly_updates_path`.

### Views

`app/views/mentor/` → `app/views/partner/` (all files moved, no content changes).

### Routes

```ruby
namespace :partner do
  resources :startups, only: [:index, :show] do
    resources :monthly_updates, only: [:index, :new, :create]
  end
end
```

URL paths change: `/mentor/startups/...` → `/partner/startups/...`
Route helpers change: `mentor_startup_path` → `partner_startup_path`, etc.

---

## 3. `mentor` namespace (new)

For `independent_mentor` users only.

### Controllers

- `app/controllers/mentor/base_controller.rb` — `Mentor::BaseController`, gated by `independent_mentor?`
- `app/controllers/mentor/dashboard_controller.rb` — `Mentor::DashboardController#show`

### Views

- `app/views/mentor/dashboard/show.html.erb` — placeholder view

### Routes

```ruby
namespace :mentor do
  resource :dashboard, only: [:show]
end
```

URL: `/mentor/dashboard`, helper: `mentor_dashboard_path`

---

## 4. Out of Scope

- Admin UI for promoting users to `partner_mentor`
- Any portal functionality for `independent_mentor` beyond the dashboard stub
- Changes to `MentorRequestsController` or the `mentor_requests` flow
