# Startup Creation Flow — Design Spec

**Date:** 2026-06-03  
**Branch:** feat/add-startup-creation-flow

---

## Overview

A flow that allows founders to draft a startup application (`StartupRequest`) and submit it to create a tracked `Startup`. The draft can be saved incrementally; submission is a separate explicit action that validates all required fields.

---

## Data Models

### User
- Add `role` column: string enum `[:founder]`, default `founder`
- Add associations:
  - `has_many :startup_requests, dependent: :destroy`
  - `has_many :startups, dependent: :destroy`

### StartupRequest
Represents a draft startup application. All fields are optional.

| Column | Type | Notes |
|---|---|---|
| `user_id` | integer | FK, not null |
| `name` | string | nullable |
| `site` | string | nullable |
| `description` | string | nullable |
| `industry` | string | enum: `fintech`, `edtech`, `healthtech`, `saas`, `marketplace`, `other` |
| `stage` | string | enum: `pre_seed`, `seed`, `series_a` |
| `request_data` | json | nullable |
| `status` | string | enum: `not_sent`, `sent`; default `not_sent` |

`store_accessor :request_data` keys:
- **team**: `team_users`
- **investment**: `round`, `assessment`, `goal`
- **metrics**: `mrr`, `clients_count`, `main_question`

All store_accessor fields are optional on this model.

### Startup
Represents a submitted and tracked startup. All `request_data` sub-fields are required at the model level.

| Column | Type | Notes |
|---|---|---|
| `user_id` | integer | FK, not null |
| `startup_request_id` | integer | FK, not null |
| `name` | string | nullable |
| `site` | string | nullable |
| `description` | string | nullable |
| `industry` | string | enum: same as StartupRequest |
| `stage` | string | enum: same as StartupRequest |
| `request_data` | json | all sub-fields required |
| `tracking_status` | string | enum: `created`, `ai_reviewed`, `reviewed`, `mentor_assigned`; default `created` |

`store_accessor :request_data` keys: same as StartupRequest — `team_users`, `round`, `assessment`, `goal`, `mrr`, `clients_count`, `main_question`. All required via model validations.

---

## Routing

```ruby
resource :profile, only: [:show], controller: :users
resources :startup_requests, only: [:new, :create, :edit, :update]
resources :startups, only: [:create, :show]
```

- `/profile` — current user's profile (no `:id` in URL)
- `/startup_requests/new` — new draft form
- `/startup_requests/:id/edit` — edit draft form
- `/startups` — create a startup from a draft (POST)
- `/startups/:id` — startup dashboard (GET)

---

## Controllers

### StartupRequestsController
All actions require authentication.

- **new** — builds unsaved `StartupRequest` for `Current.session.user`
- **create** — creates StartupRequest with status `:not_sent`, redirects to `edit_startup_request_path`
- **edit** — finds request via `Current.session.user.startup_requests.find(params[:id])`; 404 if not found
- **update** — updates draft, redirects back to `edit_startup_request_path`

### StartupsController
All actions require authentication.

- **create** — finds `StartupRequest` by `params[:startup_request_id]` scoped to `Current.session.user`; copies all fields into a new `Startup`; validates (all `request_data` sub-fields required via `validates :field, presence: true` on Startup model); on success: marks StartupRequest as `:sent`, saves Startup, redirects to `startups#show`; on failure: re-renders the startup_request edit form with errors
- **show** — finds `Startup` scoped to `Current.session.user`; renders with custom `startup` layout; 404 if not found

### UsersController
Requires authentication.

- **show** — renders `current_user.startup_requests` (links to edit) and `current_user.startups` (links to show)

---

## Views

### Form (`startup_requests/_form.html.erb`)
Shared partial used by `new` and `edit`. Single long-page form with four sections:

1. **Basic info** — name, site, description, industry (select), stage (select)
2. **Team** — team_users
3. **Investment** — round, assessment, goal
4. **Metrics** — mrr, clients_count, main_question

Two submit buttons at the bottom:
- **Save** — submits to `startup_requests#create` (new) or `#update` (edit)
- **Send** — uses `formaction` pointing to `startups_path` (POST); carries `startup_request_id` as hidden field. On `new` (no saved record yet), the Send button is disabled or absent — users must Save first to get an edit URL, then Send from the edit form.

### startups/show.html.erb
Rendered with `layouts/startup`. Displays:
- Startup name and `tracking_status`
- Dummy nav links (no routes): Dashboard, Pulse, Calendar, Tasks, Metrics

### users/show.html.erb
- Section "Мои заявки" — lists `startup_requests`, each with link to edit
- Section "Мои стартапы" — lists `startups`, each with link to show

---

## I18n

- Add `config/locales/ru.yml`
- Set `config.i18n.default_locale = :ru` in `application.rb`
- All view text via `t()` helpers: labels, button text, section headers, enum display values, flash messages, validation error messages

---

## Testing

Request specs (`spec/requests/`) using FactoryBot for test data.

### factories
- `factories/users.rb`
- `factories/startup_requests.rb`
- `factories/startups.rb`

### spec/requests/startup_requests_spec.rb
- `GET /startup_requests/new` — redirects when unauthenticated; renders form when authenticated
- `POST /startup_requests` — creates draft with status `:not_sent`, redirects to edit; rejects unauthenticated
- `GET /startup_requests/:id/edit` — renders form for own request; 404 for another user's request
- `PATCH /startup_requests/:id` — updates draft, redirects to edit; rejects unauthenticated; 404 for other user's request

### spec/requests/startups_spec.rb
- `POST /startups` — creates Startup, marks request as `:sent`, redirects to show; renders errors when required `request_data` fields missing; rejects unauthenticated; 404 for other user's startup_request
- `GET /startups/:id` — renders custom layout with tracking_status; rejects unauthenticated; 404 for other user's startup

### spec/requests/users_spec.rb
- `GET /profile` — redirects when unauthenticated; renders startup_requests and startups lists for current user
