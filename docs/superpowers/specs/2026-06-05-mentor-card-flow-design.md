# Mentor Card Flow — Design Spec

**Date:** 2026-06-05
**Branch:** feat/improve-login-mentor-flow

## Overview

After login or registration, an independent mentor who has not completed their mentor card must be redirected to fill it out before accessing any mentor namespace page. This spec covers the redirect gate, the expanded mentor card data model (17 questionnaire fields stored in a JSON column), and a single-page edit form.

---

## 1. Data Model

### Migration

Add two columns to `mentor_cards`:

| Column | Type | Default | Notes |
|--------|------|---------|-------|
| `info` | `jsonb` | `{}` | Stores all 17 qm fields |
| `status` | `string` | `pending` | Values: `pending`, `completed` |

Existing columns (`current_position`, `participation_format`, `expertise`, `recommended_by`) are left unchanged — they belong to the partner-facing mentor request flow.

### `info` JSON structure

```json
{
  "full_name": "",
  "age": null,
  "city": "",
  "current_role": "",
  "strengths": "",
  "achievements": "",
  "entrepreneurship_years": null,
  "top_industries": "",
  "has_mentoring_experience": null,
  "mentoring_experience_details": "",
  "preferred_stages": [],
  "preferred_startup_industries": "",
  "help_topics": [],
  "available_2h_monthly": null,
  "open_to_board": null,
  "willing_to_invest": null,
  "investment_details": "",
  "interested_in_equity": null,
  "superpower": ""
}
```

Field-to-question mapping:

| Key | qm | Type | Max chars | Matching |
|-----|----|------|-----------|---------|
| `full_name` | qm1 | text | — | |
| `age` | qm2 | integer | — | |
| `city` | qm3 | text | — | |
| `current_role` | qm4 | text | 25 | |
| `strengths` | qm5 | text | 90 | ✓ |
| `achievements` | qm6 | textarea | — | ✓ |
| `entrepreneurship_years` | qm7 | integer | — | |
| `top_industries` | qm8 | text | 90 | ✓ |
| `has_mentoring_experience` | qm9 | boolean | — | |
| `mentoring_experience_details` | qm9 | textarea | — | |
| `preferred_stages` | qm10 | multiselect | — | |
| `preferred_startup_industries` | qm11 | textarea | — | ✓ |
| `help_topics` | qm12 | multiselect | — | ✓ |
| `available_2h_monthly` | qm13 | boolean | — | |
| `open_to_board` | qm14 | boolean | — | |
| `willing_to_invest` | qm15 | boolean | — | |
| `investment_details` | qm15 | text | — | |
| `interested_in_equity` | qm16 | boolean | — | |
| `superpower` | qm17 | textarea | — | |

### `MentorCard` model changes

- `store_accessor :info` for all keys above
- `completed?` method: returns true when all required fields are non-blank (booleans non-nil, multiselects non-empty)
- `before_save` callback: sets `status = "completed"` when `completed?` is true; `"pending"` otherwise
- Keep existing `enum :participation_format` but remove `validates :participation_format, presence: true` from `MentorCard` — this field is not included in the new mentor card form and would block saves. The partner request flow uses `MentorRequest` (a separate model), not `MentorCard`, so removing this validation has no impact on that flow.

**Required fields for `completed` status:** all 19 keys except `mentoring_experience_details` (optional, only relevant when `has_mentoring_experience` is true) and `investment_details` (optional, only relevant when `willing_to_invest` is true).

---

## 2. Routing

Add `resource :mentor_card` (singular resource, edit + update only) inside the mentor namespace:

```ruby
namespace :mentor do
  resource :dashboard, only: [:show]
  resource :mentor_card, only: [:edit, :update]   # new
  resources :requests, only: [:index]
  resources :mentors, only: [:index, :show]
end
```

Named paths:
- `edit_mentor_mentor_card_path` → GET `/mentor/mentor_card/edit`
- `mentor_mentor_card_path` → PATCH `/mentor/mentor_card`

---

## 3. Controllers

### `Mentor::BaseController`

Add `require_mentor_card!` before_action after `require_independent_mentor!`:

```ruby
before_action :require_independent_mentor!
before_action :require_mentor_card!

def require_mentor_card!
  card = Current.session.user.mentor_card
  redirect_to edit_mentor_mentor_card_path unless card&.completed?
end
```

`completed?` is a model method checking `status == "completed"`.

### `Mentor::MentorCardsController`

```ruby
class Mentor::MentorCardsController < Mentor::BaseController
  skip_before_action :require_mentor_card!

  def edit
    @mentor_card = Current.session.user.mentor_card || 
                   Current.session.user.build_mentor_card
  end

  def update
    @mentor_card = Current.session.user.mentor_card || 
                   Current.session.user.build_mentor_card
    if @mentor_card.update(mentor_card_params)
      redirect_to mentor_dashboard_path, notice: "Profile saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def mentor_card_params
    params.require(:mentor_card).permit(
      info: [
        :full_name, :age, :city, :current_role, :strengths, :achievements,
        :entrepreneurship_years, :top_industries, :has_mentoring_experience,
        :mentoring_experience_details, :preferred_startup_industries,
        :available_2h_monthly, :open_to_board, :willing_to_invest,
        :investment_details, :interested_in_equity, :superpower,
        preferred_stages: [], help_topics: []
      ]
    )
  end
end
```

The `after_save` callback on `MentorCard` handles status promotion automatically on update.

---

## 4. Form View

File: `app/views/mentor/mentor_cards/edit.html.erb`

Single-page form, mentor layout, using existing `.card` and `.btn` CSS classes.

**Field groups:**

1. **Personal** (qm1–qm3): `full_name` (text), `age` (number), `city` (text)
2. **Professional** (qm4–qm8): `current_role` (text, maxlength 25), `strengths` (text, maxlength 90), `achievements` (textarea), `entrepreneurship_years` (number), `top_industries` (text, maxlength 90)
3. **Mentoring experience** (qm9): boolean radio (yes/no); conditional textarea `mentoring_experience_details` shown when yes (Stimulus or simple JS)
4. **Startup preferences** (qm10–qm12):
   - `preferred_stages`: checkboxes — idea, pre-seed, seed, Series A, growth
   - `preferred_startup_industries`: textarea
   - `help_topics`: checkboxes — strategy, fundraising, HR, product, sales, legal, marketing
5. **Commitments** (qm13–qm16): boolean radio groups for each; qm15 conditionally shows `investment_details` text field
6. **Superpower** (qm17): textarea

---

## 5. Status Logic

- `status` defaults to `pending` on create
- Every `update` saves all `info` fields as provided
- `after_save` evaluates `completed?` and sets `status` accordingly
- `completed?` checks: all scalar required fields present (non-blank string / non-nil boolean/integer) AND `preferred_stages.present?` AND `help_topics.present?`
- `Mentor::BaseController#require_mentor_card!` redirects to card edit unless `card&.status == "completed"`

---

## Out of Scope

- Multi-step wizard (single page only)
- Editing existing `participation_format`, `current_position`, `expertise`, `recommended_by` via this form (those belong to the partner request flow)
- Partner-facing view changes for the new `info` fields (separate task)
