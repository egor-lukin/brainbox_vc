# Mentor Card Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** After login, redirect independent mentors without a completed mentor card to fill out a 17-question profile form before accessing any mentor namespace page.

**Architecture:** Add `info` (jsonb) and `status` columns to `mentor_cards`. Expose all 17 questionnaire fields via `store_accessor`. A `before_save` callback computes status from field completeness. `Mentor::BaseController` gates all mentor pages behind a completed card check, skipped only by `Mentor::MentorCardsController`.

**Tech Stack:** Rails 8, PostgreSQL (jsonb), RSpec, FactoryBot

---

## File Map

| Action | File |
|--------|------|
| Create | `db/migrate/TIMESTAMP_add_info_and_status_to_mentor_cards.rb` |
| Modify | `app/models/mentor_card.rb` |
| Modify | `spec/models/mentor_card_spec.rb` |
| Modify | `spec/factories/mentor_cards.rb` |
| Modify | `config/routes.rb` |
| Modify | `app/controllers/mentor/base_controller.rb` |
| Create | `app/controllers/mentor/mentor_cards_controller.rb` |
| Modify | `spec/requests/mentor/dashboard_spec.rb` |
| Create | `spec/requests/mentor/mentor_cards_spec.rb` |
| Create | `app/views/mentor/mentor_cards/edit.html.erb` |
| Modify | `app/views/layouts/mentor.html.erb` |

---

## Task 1: Migration — add `info` and `status` to mentor_cards

**Files:**
- Create: `db/migrate/TIMESTAMP_add_info_and_status_to_mentor_cards.rb`

- [ ] **Step 1: Generate the migration**

```bash
rails generate migration AddInfoAndStatusToMentorCards info:jsonb status:string
```

- [ ] **Step 2: Edit the generated migration to set defaults**

Open the newly created file in `db/migrate/` and replace its `change` method body:

```ruby
def change
  add_column :mentor_cards, :info, :jsonb, default: {}, null: false
  add_column :mentor_cards, :status, :string, default: "pending", null: false
end
```

- [ ] **Step 3: Run the migration**

```bash
rails db:migrate
```

Expected: `== AddInfoAndStatusToMentorCards: migrated` with no errors.

- [ ] **Step 4: Verify schema**

```bash
grep -A 5 "add_column.*mentor_cards.*info\|add_column.*mentor_cards.*status" db/schema.rb
```

Expected: both `info` and `status` columns appear.

- [ ] **Step 5: Commit**

```bash
git add db/migrate/ db/schema.rb
git commit -m "feat: add info jsonb and status columns to mentor_cards"
```

---

## Task 2: MentorCard model — store_accessor, completed?, before_save

**Files:**
- Modify: `app/models/mentor_card.rb`
- Modify: `spec/models/mentor_card_spec.rb`

- [ ] **Step 1: Write failing model specs**

Replace the full contents of `spec/models/mentor_card_spec.rb` with:

```ruby
require 'rails_helper'

RSpec.describe MentorCard, type: :model do
  describe "associations" do
    it "belongs to a mentor User" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor)
      expect(card.mentor).to eq(mentor)
    end

    it "is accessible from the User as mentor_card" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor)
      expect(mentor.mentor_card).to eq(card)
    end

    it "enforces one card per mentor" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      duplicate = build(:mentor_card, mentor: mentor)
      expect(duplicate).not_to be_valid
    end
  end

  describe "enums" do
    it "accepts all participation_format values" do
      expect(MentorCard.participation_formats.keys).to match_array(
        %w[time_on_equity resources_on_equity time_and_money unknown]
      )
    end
  end

  describe "store_accessor on :info" do
    it "reads and writes full_name through the info jsonb column" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, full_name: "Ivan Petrov")
      card.reload
      expect(card.full_name).to eq("Ivan Petrov")
    end

    it "reads and writes preferred_stages array through info" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, preferred_stages: ["seed", "Series A"])
      card.reload
      expect(card.preferred_stages).to eq(["seed", "Series A"])
    end
  end

  describe "#completed?" do
    let(:mentor) { create(:user, :independent_mentor) }

    it "returns false when info fields are blank" do
      card = create(:mentor_card, mentor: mentor)
      expect(card.completed?).to be false
    end

    it "returns true when all required fields are filled" do
      card = create(:mentor_card, :completed, mentor: mentor)
      expect(card.completed?).to be true
    end

    it "returns false when a scalar field is missing" do
      card = create(:mentor_card, :completed, mentor: mentor, superpower: nil)
      expect(card.completed?).to be false
    end

    it "returns false when an array field is empty" do
      card = create(:mentor_card, :completed, mentor: mentor, preferred_stages: [])
      expect(card.completed?).to be false
    end
  end

  describe "status" do
    let(:mentor) { create(:user, :independent_mentor) }

    it "defaults to pending" do
      card = create(:mentor_card, mentor: mentor)
      expect(card.status).to eq("pending")
    end

    it "becomes completed when all required fields are present on save" do
      card = create(:mentor_card, :completed, mentor: mentor)
      expect(card.status).to eq("completed")
    end

    it "stays pending when a required field is missing" do
      card = create(:mentor_card, :completed, mentor: mentor)
      card.update!(superpower: nil)
      expect(card.reload.status).to eq("pending")
    end
  end
end
```

- [ ] **Step 2: Run specs to confirm they fail**

```bash
bundle exec rspec spec/models/mentor_card_spec.rb --format documentation
```

Expected: failures on `store_accessor`, `completed?`, and `status` examples. The existing association/enum examples should still pass (or fail only due to missing `:completed` factory trait — that's expected).

- [ ] **Step 3: Implement model changes**

Replace the full contents of `app/models/mentor_card.rb` with:

```ruby
class MentorCard < ApplicationRecord
  belongs_to :mentor, class_name: "User"

  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }

  store_accessor :info,
    :full_name, :age, :city, :current_role, :strengths, :achievements,
    :entrepreneurship_years, :top_industries, :has_mentoring_experience,
    :mentoring_experience_details, :preferred_startup_industries,
    :available_2h_monthly, :open_to_board, :willing_to_invest,
    :investment_details, :interested_in_equity, :superpower,
    :preferred_stages, :help_topics

  validates :mentor_id, uniqueness: true

  before_save :update_status

  SCALAR_REQUIRED_FIELDS = %i[
    full_name age city current_role strengths achievements
    entrepreneurship_years top_industries has_mentoring_experience
    preferred_startup_industries available_2h_monthly open_to_board
    willing_to_invest interested_in_equity superpower
  ].freeze

  ARRAY_REQUIRED_FIELDS = %i[preferred_stages help_topics].freeze

  def completed?
    SCALAR_REQUIRED_FIELDS.all? { |f| send(f).present? } &&
      ARRAY_REQUIRED_FIELDS.all? { |f| Array(send(f)).any? }
  end

  private

  def update_status
    self.status = completed? ? "completed" : "pending"
  end
end
```

- [ ] **Step 4: Run specs to confirm they pass**

```bash
bundle exec rspec spec/models/mentor_card_spec.rb --format documentation
```

Expected: all examples pending/failing only on `:completed` factory trait (Task 3 fixes that). The `store_accessor` and `completed?` examples will pass once the factory has the trait. Re-run after Task 3.

- [ ] **Step 5: Commit**

```bash
git add app/models/mentor_card.rb spec/models/mentor_card_spec.rb
git commit -m "feat: add store_accessor, completed?, and status logic to MentorCard"
```

---

## Task 3: Update factory with `:completed` trait

**Files:**
- Modify: `spec/factories/mentor_cards.rb`

- [ ] **Step 1: Update the factory**

Replace the full contents of `spec/factories/mentor_cards.rb` with:

```ruby
FactoryBot.define do
  factory :mentor_card do
    association :mentor, factory: [ :user, :independent_mentor ]
    current_position { "Partner at Example VC" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling and go-to-market" }
    recommended_by { "John Smith" }

    trait :completed do
      full_name { "Ivan Petrov" }
      age { "35" }
      city { "Moscow" }
      current_role { "CEO at StartupX" }
      strengths { "Strategy, product, fundraising" }
      achievements { "Raised $5M Series A, scaled team 0→40" }
      entrepreneurship_years { "10" }
      top_industries { "SaaS, Fintech, EdTech" }
      has_mentoring_experience { "true" }
      preferred_startup_industries { "B2B SaaS, marketplace" }
      available_2h_monthly { "true" }
      open_to_board { "false" }
      willing_to_invest { "false" }
      interested_in_equity { "true" }
      superpower { "Building high-performance teams from scratch" }
      preferred_stages { [ "seed", "Series A" ] }
      help_topics { [ "strategy", "fundraising" ] }
    end
  end
end
```

- [ ] **Step 2: Run model specs to confirm all pass**

```bash
bundle exec rspec spec/models/mentor_card_spec.rb --format documentation
```

Expected: all examples pass.

- [ ] **Step 3: Run full suite to check for regressions**

```bash
bundle exec rspec --format progress
```

Expected: no new failures.

- [ ] **Step 4: Commit**

```bash
git add spec/factories/mentor_cards.rb
git commit -m "test: add :completed trait to mentor_card factory"
```

---

## Task 4: Routes — add mentor_card resource

**Files:**
- Modify: `config/routes.rb`

- [ ] **Step 1: Add the resource**

In `config/routes.rb`, inside the `namespace :mentor` block, add `resource :mentor_card, only: [:edit, :update]` after `resource :dashboard`:

```ruby
namespace :mentor do
  resource :dashboard, only: [ :show ]
  resource :mentor_card, only: [ :edit, :update ]
  resources :requests, only: [ :index ]
  resources :mentors, only: [ :index, :show ]
end
```

- [ ] **Step 2: Verify the routes are generated**

```bash
rails routes | grep mentor_card
```

Expected output:
```
edit_mentor_mentor_card GET    /mentor/mentor_card/edit(.:format) mentor/mentor_cards#edit
     mentor_mentor_card PATCH  /mentor/mentor_card(.:format)      mentor/mentor_cards#update
                        PUT    /mentor/mentor_card(.:format)      mentor/mentor_cards#update
```

- [ ] **Step 3: Commit**

```bash
git add config/routes.rb
git commit -m "feat: add mentor_card resource route in mentor namespace"
```

---

## Task 5: Mentor::BaseController — card gate + update dashboard spec

**Files:**
- Modify: `app/controllers/mentor/base_controller.rb`
- Modify: `spec/requests/mentor/dashboard_spec.rb`

- [ ] **Step 1: Write failing dashboard specs**

Replace the full contents of `spec/requests/mentor/dashboard_spec.rb` with:

```ruby
require 'rails_helper'

RSpec.describe "Mentor::Dashboard", type: :request do
  describe "GET /mentor/dashboard" do
    it "redirects unauthenticated users to sign in" do
      get mentor_dashboard_path
      expect(response).to redirect_to(login_path)
    end

    it "redirects founder users to root" do
      sign_in(create(:user))
      get mentor_dashboard_path
      expect(response).to redirect_to(root_path)
    end

    it "redirects partner_mentor users to root" do
      sign_in(create(:user, :partner_mentor))
      get mentor_dashboard_path
      expect(response).to redirect_to(root_path)
    end

    it "redirects independent_mentor without a completed card to card edit" do
      sign_in(create(:user, :independent_mentor))
      get mentor_dashboard_path
      expect(response).to redirect_to(edit_mentor_mentor_card_path)
    end

    it "redirects independent_mentor with a pending card to card edit" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      sign_in(mentor)
      get mentor_dashboard_path
      expect(response).to redirect_to(edit_mentor_mentor_card_path)
    end

    it "returns 200 for independent_mentor with a completed card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, :completed, mentor: mentor)
      sign_in(mentor)
      get mentor_dashboard_path
      expect(response).to have_http_status(:ok)
    end
  end
end
```

- [ ] **Step 2: Run the dashboard spec to confirm new tests fail**

```bash
bundle exec rspec spec/requests/mentor/dashboard_spec.rb --format documentation
```

Expected: the two new examples ("redirects...without a completed card" and "redirects...with a pending card") fail. The "returns 200" example also fails (currently passes without a card).

- [ ] **Step 3: Implement the gate in BaseController**

Replace `app/controllers/mentor/base_controller.rb` with:

```ruby
class Mentor::BaseController < ApplicationController
  before_action :require_independent_mentor!
  before_action :require_mentor_card!

  layout "mentor"

  private

  def require_independent_mentor!
    redirect_to root_path unless Current.session.user.independent_mentor?
  end

  def require_mentor_card!
    card = Current.session.user.mentor_card
    redirect_to edit_mentor_mentor_card_path unless card&.completed?
  end
end
```

- [ ] **Step 4: Run dashboard spec to confirm all pass**

```bash
bundle exec rspec spec/requests/mentor/dashboard_spec.rb --format documentation
```

Expected: all 6 examples pass. (The `Mentor::MentorCardsController` doesn't exist yet, so visiting `edit_mentor_mentor_card_path` would 404 — but the redirect assertion only checks the response code/location, not that the destination renders.)

- [ ] **Step 5: Commit**

```bash
git add app/controllers/mentor/base_controller.rb spec/requests/mentor/dashboard_spec.rb
git commit -m "feat: gate mentor pages behind completed mentor card"
```

---

## Task 6: Mentor::MentorCardsController — controller + request spec

**Files:**
- Create: `app/controllers/mentor/mentor_cards_controller.rb`
- Create: `spec/requests/mentor/mentor_cards_spec.rb`

- [ ] **Step 1: Write failing request spec**

Create `spec/requests/mentor/mentor_cards_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "Mentor::MentorCards", type: :request do
  describe "GET /mentor/mentor_card/edit" do
    it "redirects unauthenticated users to sign in" do
      get edit_mentor_mentor_card_path
      expect(response).to redirect_to(login_path)
    end

    it "redirects non-mentor users to root" do
      sign_in(create(:user))
      get edit_mentor_mentor_card_path
      expect(response).to redirect_to(root_path)
    end

    it "returns 200 for a mentor without a card (builds new one)" do
      sign_in(create(:user, :independent_mentor))
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end

    it "returns 200 for a mentor with an incomplete card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      sign_in(mentor)
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end

    it "returns 200 for a mentor with a completed card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, :completed, mentor: mentor)
      sign_in(mentor)
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /mentor/mentor_card" do
    let(:mentor) { create(:user, :independent_mentor) }

    before { sign_in(mentor) }

    it "creates a mentor card for a mentor that has none" do
      expect {
        patch mentor_mentor_card_path, params: {
          mentor_card: { full_name: "Ivan Petrov" }
        }
      }.to change(MentorCard, :count).by(1)
    end

    it "updates info fields and saves them" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Anna Smirnova", city: "SPb" }
      }
      card = mentor.reload.mentor_card
      expect(card.full_name).to eq("Anna Smirnova")
      expect(card.city).to eq("SPb")
    end

    it "redirects to dashboard after save" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Ivan" }
      }
      expect(response).to redirect_to(mentor_dashboard_path)
    end

    it "sets status to completed when all required fields are present" do
      completed_params = {
        full_name: "Ivan Petrov", age: "35", city: "Moscow",
        current_role: "CEO", strengths: "Strategy",
        achievements: "Built a team", entrepreneurship_years: "10",
        top_industries: "SaaS", has_mentoring_experience: "true",
        preferred_startup_industries: "B2B SaaS",
        available_2h_monthly: "true", open_to_board: "false",
        willing_to_invest: "false", interested_in_equity: "true",
        superpower: "Team building",
        preferred_stages: [ "seed" ], help_topics: [ "strategy" ]
      }
      patch mentor_mentor_card_path, params: { mentor_card: completed_params }
      expect(mentor.reload.mentor_card.status).to eq("completed")
    end

    it "keeps status pending when required fields are missing" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Ivan" }
      }
      expect(mentor.reload.mentor_card.status).to eq("pending")
    end
  end
end
```

- [ ] **Step 2: Run spec to confirm it fails**

```bash
bundle exec rspec spec/requests/mentor/mentor_cards_spec.rb --format documentation
```

Expected: failures with `ActionController::RoutingError` or `AbstractController::ActionNotFound` because the controller doesn't exist yet.

- [ ] **Step 3: Create the controller**

Create `app/controllers/mentor/mentor_cards_controller.rb`:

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
      redirect_to mentor_dashboard_path, notice: "Профиль сохранён."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def mentor_card_params
    params.require(:mentor_card).permit(
      :full_name, :age, :city, :current_role, :strengths, :achievements,
      :entrepreneurship_years, :top_industries, :has_mentoring_experience,
      :mentoring_experience_details, :preferred_startup_industries,
      :available_2h_monthly, :open_to_board, :willing_to_invest,
      :investment_details, :interested_in_equity, :superpower,
      preferred_stages: [], help_topics: []
    )
  end
end
```

- [ ] **Step 4: Run spec to confirm it passes**

```bash
bundle exec rspec spec/requests/mentor/mentor_cards_spec.rb --format documentation
```

Expected: all examples pass.

- [ ] **Step 5: Run full suite to check for regressions**

```bash
bundle exec rspec --format progress
```

Expected: no failures.

- [ ] **Step 6: Commit**

```bash
git add app/controllers/mentor/mentor_cards_controller.rb spec/requests/mentor/mentor_cards_spec.rb
git commit -m "feat: add Mentor::MentorCardsController with edit and update actions"
```

---

## Task 7: View — edit form + nav link

**Files:**
- Create: `app/views/mentor/mentor_cards/edit.html.erb`
- Modify: `app/views/layouts/mentor.html.erb`

- [ ] **Step 1: Create the views directory**

```bash
mkdir -p app/views/mentor/mentor_cards
```

- [ ] **Step 2: Create the edit view**

Create `app/views/mentor/mentor_cards/edit.html.erb`:

```erb
<div class="page-wrapper">
  <div class="mb-32">
    <p class="eyebrow">Mentor</p>
    <h1 style="font-size: clamp(28px, 4vw, 44px); font-weight: 800;">Профиль ментора</h1>
    <p style="color: var(--color-muted); margin-top: 8px;">
      Заполните все поля, чтобы начать получать заявки от стартапов.
    </p>
  </div>

  <%= form_with model: @mentor_card, url: mentor_mentor_card_path, method: :patch, local: true do |f| %>
    <% if @mentor_card.errors.any? %>
      <div class="card" style="border-color: var(--color-danger); margin-bottom: 24px;">
        <ul>
          <% @mentor_card.errors.full_messages.each do |msg| %>
            <li><%= msg %></li>
          <% end %>
        </ul>
      </div>
    <% end %>

    <%# ── Personal ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">О вас</h2>

      <div style="margin-bottom: 16px;">
        <%= f.label :full_name, "Имя и Фамилия", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_field :full_name, class: "input", style: "width:100%;" %>
      </div>

      <div style="margin-bottom: 16px;">
        <%= f.label :age, "Сколько вам лет?", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.number_field :age, class: "input", style: "width:100%;", min: 18, max: 99 %>
      </div>

      <div style="margin-bottom: 0;">
        <%= f.label :city, "В каком городе вы находитесь?", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_field :city, class: "input", style: "width:100%;" %>
      </div>
    </div>

    <%# ── Professional ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Профессиональный опыт</h2>

      <div style="margin-bottom: 16px;">
        <%= f.label :current_role, "Чем вы занимаетесь сейчас? (должность и компания, до 25 знаков)", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_field :current_role, class: "input", style: "width:100%;", maxlength: 25 %>
      </div>

      <div style="margin-bottom: 16px;">
        <%= f.label :strengths, "Ваши сильные стороны и ключевые компетенции (до 90 знаков)", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_field :strengths, class: "input", style: "width:100%;", maxlength: 90 %>
      </div>

      <div style="margin-bottom: 16px;">
        <%= f.label :achievements, "Какими достижениями вы гордитесь?", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_area :achievements, class: "input", style: "width:100%; min-height:100px;" %>
      </div>

      <div style="margin-bottom: 16px;">
        <%= f.label :entrepreneurship_years, "Сколько лет вашему опыту предпринимательства?", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.number_field :entrepreneurship_years, class: "input", style: "width:100%;", min: 0, max: 60 %>
      </div>

      <div style="margin-bottom: 0;">
        <%= f.label :top_industries, "В каких отраслях у вас наибольший опыт? (до 90 знаков)", style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= f.text_field :top_industries, class: "input", style: "width:100%;", maxlength: 90 %>
      </div>
    </div>

    <%# ── Mentoring experience ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Опыт менторства</h2>

      <div style="margin-bottom: 16px;">
        <p style="font-weight:600; margin-bottom:8px;">Был ли у вас опыт менторства?</p>
        <label style="display:inline-flex; align-items:center; gap:8px; margin-right:16px;">
          <%= radio_button_tag "mentor_card[has_mentoring_experience]", "true",
              @mentor_card.has_mentoring_experience == "true",
              data: { toggles: "mentoring-details" } %>
          Да
        </label>
        <label style="display:inline-flex; align-items:center; gap:8px;">
          <%= radio_button_tag "mentor_card[has_mentoring_experience]", "false",
              @mentor_card.has_mentoring_experience == "false",
              data: { toggles: "mentoring-details" } %>
          Нет
        </label>
      </div>

      <div id="mentoring-details" style="<%= @mentor_card.has_mentoring_experience == 'true' ? '' : 'display:none;' %>">
        <%= label_tag "mentor_card[mentoring_experience_details]", "Расскажите подробнее об опыте менторства",
            style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= text_area_tag "mentor_card[mentoring_experience_details]",
            @mentor_card.mentoring_experience_details,
            class: "input", style: "width:100%; min-height:80px;" %>
      </div>
    </div>

    <%# ── Startup preferences ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Предпочтения по стартапам</h2>

      <div style="margin-bottom: 16px;">
        <p style="font-weight:600; margin-bottom:8px;">Стартапы на какой стадии вам наиболее интересны?</p>
        <% stages = ["idea", "pre-seed", "seed", "Series A", "growth"] %>
        <% stages.each do |stage| %>
          <label style="display:inline-flex; align-items:center; gap:6px; margin-right:12px; margin-bottom:8px;">
            <%= check_box_tag "mentor_card[preferred_stages][]", stage,
                Array(@mentor_card.preferred_stages).include?(stage) %>
            <%= stage %>
          </label>
        <% end %>
      </div>

      <div style="margin-bottom: 16px;">
        <%= label_tag "mentor_card[preferred_startup_industries]",
            "Стартапы в какой отрасли вам интересно консультировать?",
            style: "display:block; font-weight:600; margin-bottom:4px;" %>
        <%= text_area_tag "mentor_card[preferred_startup_industries]",
            @mentor_card.preferred_startup_industries,
            class: "input", style: "width:100%; min-height:80px;" %>
      </div>

      <div style="margin-bottom: 0;">
        <p style="font-weight:600; margin-bottom:8px;">В каких темах интересно помогать фаундеру?</p>
        <% topics = ["strategy", "fundraising", "HR", "product", "sales", "legal", "marketing"] %>
        <% topics.each do |topic| %>
          <label style="display:inline-flex; align-items:center; gap:6px; margin-right:12px; margin-bottom:8px;">
            <%= check_box_tag "mentor_card[help_topics][]", topic,
                Array(@mentor_card.help_topics).include?(topic) %>
            <%= topic %>
          </label>
        <% end %>
      </div>
    </div>

    <%# ── Commitments ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">Готовность к участию</h2>

      <%# qm13 %>
      <div style="margin-bottom: 20px;">
        <p style="font-weight:600; margin-bottom:8px;">Готовы зарезервировать 2 часа в месяц для созвонов?</p>
        <label style="display:inline-flex; align-items:center; gap:8px; margin-right:16px;">
          <%= radio_button_tag "mentor_card[available_2h_monthly]", "true",
              @mentor_card.available_2h_monthly == "true" %>
          Да
        </label>
        <label style="display:inline-flex; align-items:center; gap:8px;">
          <%= radio_button_tag "mentor_card[available_2h_monthly]", "false",
              @mentor_card.available_2h_monthly == "false" %>
          Нет
        </label>
      </div>

      <%# qm14 %>
      <div style="margin-bottom: 20px;">
        <p style="font-weight:600; margin-bottom:8px;">Готовы дистанционно участвовать в Совете директоров?</p>
        <label style="display:inline-flex; align-items:center; gap:8px; margin-right:16px;">
          <%= radio_button_tag "mentor_card[open_to_board]", "true",
              @mentor_card.open_to_board == "true" %>
          Да
        </label>
        <label style="display:inline-flex; align-items:center; gap:8px;">
          <%= radio_button_tag "mentor_card[open_to_board]", "false",
              @mentor_card.open_to_board == "false" %>
          Нет
        </label>
      </div>

      <%# qm15 %>
      <div style="margin-bottom: 20px;">
        <p style="font-weight:600; margin-bottom:8px;">Готовы инвестировать собственные средства в капитал фонда?</p>
        <label style="display:inline-flex; align-items:center; gap:8px; margin-right:16px;">
          <%= radio_button_tag "mentor_card[willing_to_invest]", "true",
              @mentor_card.willing_to_invest == "true",
              data: { toggles: "invest-details" } %>
          Да
        </label>
        <label style="display:inline-flex; align-items:center; gap:8px;">
          <%= radio_button_tag "mentor_card[willing_to_invest]", "false",
              @mentor_card.willing_to_invest == "false",
              data: { toggles: "invest-details" } %>
          Нет
        </label>

        <div id="invest-details" style="<%= @mentor_card.willing_to_invest == 'true' ? 'margin-top:12px;' : 'display:none; margin-top:12px;' %>">
          <%= label_tag "mentor_card[investment_details]", "Расскажите подробнее",
              style: "display:block; font-weight:600; margin-bottom:4px;" %>
          <%= text_field_tag "mentor_card[investment_details]",
              @mentor_card.investment_details,
              class: "input", style: "width:100%;" %>
        </div>
      </div>

      <%# qm16 %>
      <div style="margin-bottom: 0;">
        <p style="font-weight:600; margin-bottom:8px;">Интересно ли увеличивать собственную долю в стартапе?</p>
        <label style="display:inline-flex; align-items:center; gap:8px; margin-right:16px;">
          <%= radio_button_tag "mentor_card[interested_in_equity]", "true",
              @mentor_card.interested_in_equity == "true" %>
          Да
        </label>
        <label style="display:inline-flex; align-items:center; gap:8px;">
          <%= radio_button_tag "mentor_card[interested_in_equity]", "false",
              @mentor_card.interested_in_equity == "false" %>
          Нет
        </label>
      </div>
    </div>

    <%# ── Superpower ── %>
    <div class="card" style="max-width: 640px; margin-bottom: 24px;">
      <h2 style="font-size: 18px; font-weight: 700; margin-bottom: 20px;">В чём сила?</h2>

      <%= f.text_area :superpower, class: "input", style: "width:100%; min-height:120px;" %>
    </div>

    <div style="max-width: 640px;">
      <%= f.submit "Сохранить профиль", class: "btn btn-primary", style: "width:100%;" %>
    </div>
  <% end %>
</div>

<script>
  document.querySelectorAll("[data-toggles]").forEach(function(radio) {
    radio.addEventListener("change", function() {
      var targetId = this.dataset.toggles;
      var target = document.getElementById(targetId);
      if (!target) return;
      var showWhen = this.value === "true";
      target.style.display = (this.checked && showWhen) ? "" : "none";
    });
  });
</script>
```

- [ ] **Step 3: Add "My Card" link to mentor nav**

In `app/views/layouts/mentor.html.erb`, add a nav link for the card edit page. Locate the `<div class="nav-links">` block and add the link:

```erb
<div class="nav-links">
  <%= link_to "Dashboard", mentor_dashboard_path, class: "nav-link" %>
  <%= link_to "Requests", mentor_requests_path, class: "nav-link" %>
  <%= link_to "My Card", edit_mentor_mentor_card_path, class: "nav-link" %>
  <%= button_to "Logout", session_path, method: :delete, class: "btn btn-ghost", form: { style: "display:inline" } %>
</div>
```

- [ ] **Step 4: Start the dev server and manually test the flow**

```bash
rails server
```

1. Visit `http://localhost:3000/mentor` (register or log in as an independent mentor)
2. Confirm you are redirected to `/mentor/mentor_card/edit`
3. Fill out all fields and submit
4. Confirm you land on the mentor dashboard
5. Revisit `/mentor/mentor_card/edit` — confirm it loads with your saved data
6. Clear one required field, save — confirm status stays pending and you still get redirected on next dashboard visit

- [ ] **Step 5: Run full test suite**

```bash
bundle exec rspec --format progress
```

Expected: all pass.

- [ ] **Step 6: Commit**

```bash
git add app/views/mentor/mentor_cards/ app/views/layouts/mentor.html.erb
git commit -m "feat: add mentor card edit form with all 17 questionnaire fields"
```
