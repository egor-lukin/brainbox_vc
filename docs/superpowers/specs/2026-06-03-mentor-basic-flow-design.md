# Mentor Basic Flow — Design Spec

**Date:** 2026-06-03

## Overview

Add a basic mentor onboarding flow: a public form for mentor applicants, a model method to approve them (creates a User + MentorCard and emails a password-setup link), and the data model changes to support mentors and mentor-to-startup assignment.

---

## Data Model

### User (additions)

| Field | Type | Notes |
|---|---|---|
| `first_name` | string | |
| `last_name` | string | |
| `role` | enum | Add `mentor` to existing `[:founder]` |
| `mentor_matcher_status` | enum | `[:active, :inactive, :not_participated]`, default: `:not_participated` |

`mentor_matcher_status` is only meaningful for users with `role: :mentor`. It indicates whether the mentor participates in matching new startups to mentors.

### MentorCard (new model)

Profile card created when a mentor is approved. One per mentor.

| Field | Type | Notes |
|---|---|---|
| `mentor_id` | integer | FK → users, `class_name: 'User'` |
| `current_position` | string | |
| `participation_format` | enum | `[:time_on_equity, :resources_on_equity, :time_and_money, :unknown]` |
| `expertise` | text | |
| `recommended_by` | string | |

### MentorRequest (new model)

Captures public applications from prospective mentors. Persists independently of whether a User is ever created.

| Field | Type | Notes |
|---|---|---|
| `first_name` | string | |
| `last_name` | string | |
| `email_address` | string | |
| `telegram` | string | |
| `current_position` | string | |
| `participation_format` | enum | `[:time_on_equity, :resources_on_equity, :time_and_money, :unknown]` |
| `expertise` | text | |
| `recommended_by` | string | |
| `status` | enum | `[:not_approved, :approved]`, default: `:not_approved` |

### Startup (additions)

| Field | Type | Notes |
|---|---|---|
| `mentor_id` | integer | FK → users, optional, `class_name: 'User'` |
| `mentor_matcher_id` | integer | FK → users, optional, `class_name: 'User'` |

`mentor` is the mentor assigned to work with the startup. `mentor_matcher` is the mentor who performed the matching.

---

## MentorRequest#approve

Model method, no controller. Called from console; future admin UI will call it.

```
1. Create User with role: :mentor, email_address, first_name, last_name, password: SecureRandom.hex(16)
2. Create MentorCard with mentor: user, current_position, participation_format, expertise, recommended_by
3. PasswordsMailer.reset(user).deliver_later
4. Update self.status = :approved
```

Steps 1–4 are wrapped in a transaction. If any step fails, no partial state is persisted.

The new User receives the standard password-reset email. They click the link and set their password via the existing `PasswordsController` — no changes to that controller needed.

---

## Controllers

### MentorRequestsController

| Action | Auth | Notes |
|---|---|---|
| `new` | unauthenticated | Renders the applicant form |
| `create` | unauthenticated | Saves MentorRequest with `status: :not_approved`, shows confirmation |

---

## Routes

```ruby
resources :mentor_requests, only: [:new, :create]
```

---

## Seeds

Create 2–3 mentor Users with MentorCards covering different `participation_format` values. Use `find_or_create_by` to keep seeds idempotent.

---

## Out of Scope

- Admin UI for approving/rejecting MentorRequests (future)
- Rejected status on MentorRequest (future)
- Invite tracking model — the existing password-reset mailer handles first-time password setup
