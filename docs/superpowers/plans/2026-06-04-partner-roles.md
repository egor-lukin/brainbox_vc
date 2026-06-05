# Partner Roles Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rename the `mentor` role to `independent_mentor`, introduce a `partner_mentor` role, rename the `mentor` namespace to `partner` (for `partner_mentor` users), and create a new `mentor` namespace with a dashboard stub for `independent_mentor` users.

**Architecture:** The `User` model's `role` enum gains two new values in place of `mentor`. A data migration updates existing rows. Two namespaced portals exist post-change: `partner/` (existing functionality, new role gate) and `mentor/` (new stub dashboard). Both use a `BaseController` pattern with a before-action guard.

**Tech Stack:** Rails 8.1, RSpec + FactoryBot, request specs for integration testing.

---

## File Map

**Modify:**
- `app/models/user.rb` — enum values, validation lambda
- `app/controllers/mentor/base_controller.rb` → **delete** (becomes `partner/base_controller.rb`)
- `app/controllers/mentor/startups_controller.rb` → **delete** (becomes `partner/startups_controller.rb`)
- `app/controllers/mentor/monthly_updates_controller.rb` → **delete** (becomes `partner/monthly_updates_controller.rb`)
- `app/controllers/mentors_controller.rb` — change `role = :mentor` to `role = :independent_mentor`
- `config/routes.rb` — rename `mentor` namespace to `partner`, add new `mentor` namespace
- `spec/factories/users.rb` — rename `:mentor` trait, add `:partner_mentor` trait
- `spec/models/user_spec.rb` — update trait references and enum expectations
- `spec/controllers/mentors_controller_spec.rb` — update role assertion and trait references

**Create:**
- `db/migrate/<timestamp>_rename_mentor_role_to_independent_mentor.rb`
- `app/controllers/partner/base_controller.rb`
- `app/controllers/partner/startups_controller.rb`
- `app/controllers/partner/monthly_updates_controller.rb`
- `app/controllers/mentor/base_controller.rb` (new, gates on `independent_mentor?`)
- `app/controllers/mentor/dashboard_controller.rb`
- `app/views/partner/startups/index.html.erb`
- `app/views/partner/startups/show.html.erb`
- `app/views/partner/monthly_updates/index.html.erb`
- `app/views/partner/monthly_updates/new.html.erb`
- `app/views/mentor/dashboard/show.html.erb`
- `spec/requests/partner/startups_spec.rb`
- `spec/requests/mentor/dashboard_spec.rb`

**Delete:**
- `app/views/mentor/startups/index.html.erb`
- `app/views/mentor/startups/show.html.erb`
- `app/views/mentor/monthly_updates/index.html.erb`
- `app/views/mentor/monthly_updates/new.html.erb`

---

## Task 1: DB migration — rename stored role value

**Files:**
- Create: `db/migrate/<timestamp>_rename_mentor_role_to_independent_mentor.rb`

- [ ] **Step 1: Generate the migration**

```bash
bin/rails generate migration RenameMentorRoleToIndependentMentor
```

- [ ] **Step 2: Replace the generated body with up/down**

Open the generated file (path will be `db/migrate/<timestamp>_rename_mentor_role_to_independent_mentor.rb`) and replace its contents:

```ruby
class RenameMentorRoleToIndependentMentor < ActiveRecord::Migration[8.1]
  def up
    User.where(role: "mentor").update_all(role: "independent_mentor")
  end

  def down
    User.where(role: "independent_mentor").update_all(role: "mentor")
  end
end
```

- [ ] **Step 3: Run the migration**

```bash
bin/rails db:migrate
```

Expected: migration runs without error, outputs the migration class name.

- [ ] **Step 4: Commit**

```bash
git add db/migrate/
git commit -m "feat: migrate mentor role value to independent_mentor"
```

---

## Task 2: Update User model enum and validation

**Files:**
- Modify: `app/models/user.rb`
- Modify: `spec/models/user_spec.rb`

- [ ] **Step 1: Write the failing spec**

Replace `spec/models/user_spec.rb` with:

```ruby
require 'rails_helper'

RSpec.describe User, type: :model do
  describe "enums" do
    it "includes independent_mentor as a valid role" do
      expect(User.roles).to include("independent_mentor")
    end

    it "includes partner_mentor as a valid role" do
      expect(User.roles).to include("partner_mentor")
    end

    it "does not include mentor as a valid role" do
      expect(User.roles).not_to include("mentor")
    end

    it "includes not_participated as default mentor_matcher_status" do
      user = build(:user, :independent_mentor)
      expect(user.mentor_matcher_status).to eq("not_participated")
    end

    it "accepts active mentor_matcher_status" do
      user = build(:user, :independent_mentor, mentor_matcher_status: :active)
      expect(user.mentor_matcher_status).to eq("active")
    end

    it "accepts inactive mentor_matcher_status" do
      user = build(:user, :independent_mentor, mentor_matcher_status: :inactive)
      expect(user.mentor_matcher_status).to eq("inactive")
    end
  end

  describe "validations" do
    it "requires first_name and last_name for independent_mentor" do
      user = build(:user, :independent_mentor, first_name: nil, last_name: nil)
      expect(user).not_to be_valid
    end

    it "requires first_name and last_name for partner_mentor" do
      user = build(:user, :partner_mentor, first_name: nil, last_name: nil)
      expect(user).not_to be_valid
    end

    it "does not require first_name and last_name for founder" do
      user = build(:user, first_name: nil, last_name: nil)
      expect(user).to be_valid
    end
  end
end
```

- [ ] **Step 2: Run specs to confirm failure**

```bash
bundle exec rspec spec/models/user_spec.rb
```

Expected: multiple failures — `independent_mentor` and `partner_mentor` not found in roles, `:independent_mentor` trait undefined.

- [ ] **Step 3: Update the User model**

Replace `app/models/user.rb` with:

```ruby
class User < ApplicationRecord
  generates_token_for :magic_login, expires_in: 15.minutes

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :startup_requests, dependent: :destroy
  has_many :startups, dependent: :destroy
  has_many :mentored_startups, class_name: "Startup", foreign_key: :mentor_id, dependent: :nullify
  has_one :mentor_card, foreign_key: :mentor_id, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true, if: -> { independent_mentor? || partner_mentor? }

  enum :role, { founder: "founder", independent_mentor: "independent_mentor", partner_mentor: "partner_mentor" }

  enum :confirmation_status, { not_approved: "not_approved", approved: "approved" }, default: :not_approved

  # TODO remove matcher info (admin only functionality)
  enum :mentor_matcher_status, {
    not_participated: "not_participated",
    active: "active",
    inactive: "inactive"
  }, default: :not_participated
end
```

- [ ] **Step 4: Run specs — they will still fail on missing factory traits**

```bash
bundle exec rspec spec/models/user_spec.rb
```

Expected: failures only about undefined `:independent_mentor` and `:partner_mentor` traits. The enum/validation specs will start passing once traits exist.

- [ ] **Step 5: Commit the model change**

```bash
git add app/models/user.rb spec/models/user_spec.rb
git commit -m "feat: add independent_mentor and partner_mentor roles"
```

---

## Task 3: Update factories and fix broken specs

**Files:**
- Modify: `spec/factories/users.rb`
- Modify: `spec/controllers/mentors_controller_spec.rb`

- [ ] **Step 1: Update the users factory**

Replace `spec/factories/users.rb` with:

```ruby
FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password" }
    password_confirmation { "password" }
    role { :founder }
    first_name { "Jane" }
    last_name { "Doe" }

    trait :independent_mentor do
      role { :independent_mentor }
    end

    trait :partner_mentor do
      role { :partner_mentor }
    end
  end
end
```

- [ ] **Step 2: Update mentors_controller_spec.rb**

Replace `spec/controllers/mentors_controller_spec.rb` with:

```ruby
require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  describe "GET /mentor" do
    it "returns 200 without authentication" do
      get mentor_path
      expect(response).to have_http_status(:ok)
    end

    it "redirects to profile when user is already signed in" do
      user = create(:user, :independent_mentor)
      sign_in(user)
      get mentor_path
      expect(response).to redirect_to(profile_path)
    end
  end

  describe "POST /mentor" do
    let(:valid_params) do
      {
        user: {
          email_address: "mentor@example.com",
          first_name: "John",
          last_name: "Smith"
        }
      }
    end

    it "creates a user with independent_mentor role and not_approved status" do
      post mentor_path, params: valid_params
      user = User.last
      expect(user.role).to eq("independent_mentor")
      expect(user.confirmation_status).to eq("not_approved")
    end

    it "sends a magic link email" do
      expect { post mentor_path, params: valid_params }
        .to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "redirects to mentor_path on success" do
      post mentor_path, params: valid_params
      expect(response).to redirect_to(mentor_path)
    end

    it "renders show with unprocessable_entity on invalid params" do
      post mentor_path, params: { user: { email_address: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
```

- [ ] **Step 3: Run all specs to see current state**

```bash
bundle exec rspec spec/models/user_spec.rb spec/controllers/mentors_controller_spec.rb
```

Expected: user_spec passes fully; mentors_controller_spec fails on `expect(user.role).to eq("independent_mentor")` (controller still sets `:mentor`).

- [ ] **Step 4: Commit the factory and spec updates**

```bash
git add spec/factories/users.rb spec/controllers/mentors_controller_spec.rb
git commit -m "test: update factories and specs for independent_mentor role"
```

---

## Task 4: Update MentorsController to create independent_mentor users

**Files:**
- Modify: `app/controllers/mentors_controller.rb`

- [ ] **Step 1: Update the controller**

In `app/controllers/mentors_controller.rb`, change line 12:

```ruby
# Before
@user.role = :mentor

# After
@user.role = :independent_mentor
```

The full file after the change:

```ruby
class MentorsController < ApplicationController
  allow_unauthenticated_access only: %i[show create]

  def show
    return redirect_to profile_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(mentor_params)
    @user.role = :independent_mentor
    @user.confirmation_status = :not_approved
    @user.password = SecureRandom.hex(32)

    if @user.save
      Auth::MagicLinkMailer.magic_link(@user).deliver_now
      redirect_to mentor_path, notice: "Check your email to sign in."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def mentor_params
    params.require(:user).permit(:email_address, :first_name, :last_name)
  end
end
```

- [ ] **Step 2: Run the spec**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb
```

Expected: all 5 examples pass.

- [ ] **Step 3: Commit**

```bash
git add app/controllers/mentors_controller.rb
git commit -m "feat: MentorsController creates independent_mentor users"
```

---

## Task 5: Rename mentor namespace to partner

**Files:**
- Create: `app/controllers/partner/base_controller.rb`
- Create: `app/controllers/partner/startups_controller.rb`
- Create: `app/controllers/partner/monthly_updates_controller.rb`
- Create: `app/views/partner/startups/index.html.erb`
- Create: `app/views/partner/startups/show.html.erb`
- Create: `app/views/partner/monthly_updates/index.html.erb`
- Create: `app/views/partner/monthly_updates/new.html.erb`
- Create: `spec/requests/partner/startups_spec.rb`
- Modify: `config/routes.rb`
- Delete: `app/controllers/mentor/` (all three files)
- Delete: `app/views/mentor/startups/` and `app/views/mentor/monthly_updates/`

- [ ] **Step 1: Write the failing request spec**

Create `spec/requests/partner/startups_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "Partner::Startups", type: :request do
  let(:partner) { create(:user, :partner_mentor) }
  let(:startup) { create(:startup, mentor: partner) }

  describe "GET /partner/startups" do
    it "redirects unauthenticated users to sign in" do
      get partner_startups_path
      expect(response).to redirect_to(new_session_path)
    end

    it "redirects independent_mentor users to root" do
      sign_in(create(:user, :independent_mentor))
      get partner_startups_path
      expect(response).to redirect_to(root_path)
    end

    it "returns 200 for partner_mentor users" do
      sign_in(partner)
      get partner_startups_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /partner/startups/:id" do
    it "returns 200 for a mentor's own startup" do
      sign_in(partner)
      get partner_startup_path(startup)
      expect(response).to have_http_status(:ok)
    end

    it "returns 404 for a startup not belonging to the mentor" do
      other_startup = create(:startup)
      sign_in(partner)
      get partner_startup_path(other_startup)
      expect(response).to have_http_status(:not_found)
    end
  end
end
```

- [ ] **Step 2: Run the spec to confirm failure**

```bash
bundle exec rspec spec/requests/partner/startups_spec.rb
```

Expected: `NameError` or routing error — `partner_startups_path` undefined.

- [ ] **Step 3: Create the partner controllers**

Create `app/controllers/partner/base_controller.rb`:

```ruby
class Partner::BaseController < ApplicationController
  before_action :require_partner_mentor!

  private

  def require_partner_mentor!
    redirect_to root_path unless Current.session.user.partner_mentor?
  end
end
```

Create `app/controllers/partner/startups_controller.rb`:

```ruby
class Partner::StartupsController < Partner::BaseController
  def index
    @startups = Current.session.user.mentored_startups
  end

  def show
    @startup = Current.session.user.mentored_startups.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
```

Create `app/controllers/partner/monthly_updates_controller.rb`:

```ruby
class Partner::MonthlyUpdatesController < Partner::BaseController
  before_action :set_startup

  def index
    @monthly_updates = @startup.monthly_updates.order(created_at: :desc)
  end

  def new
    @monthly_update = MonthlyUpdate.new
  end

  def create
    file = params[:transcript_file]
    @monthly_update = MonthlyUpdate.new

    if file.nil? || file.size > 5.megabytes
      return render :new, status: :unprocessable_entity
    end

    @monthly_update = @startup.monthly_updates.create!(raw_transcript_text: file.read)
    Workflows::MonthlyUpdateSummarizationWorkflowJob.perform_later(@monthly_update.id)
    redirect_to partner_startup_monthly_updates_path(@startup)
  end

  private

  def set_startup
    @startup = Current.session.user.mentored_startups.find(params[:startup_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
```

- [ ] **Step 4: Update routes**

Replace `config/routes.rb` with:

```ruby
Rails.application.routes.draw do
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  resource :session
  resources :passwords, param: :token

  resource :profile, only: [ :show ], controller: :users
  resource :mentor, only: [ :show, :create ]
  resources :startup_requests, only: [ :new, :create, :edit, :update ]
  resources :startups, only: [ :create, :show ]
  resources :mentor_requests, only: [ :new, :create ]

  namespace :auth do
    resources :magic_links, only: [ :new, :create, :show ], param: :token
  end

  namespace :partner do
    resources :startups, only: [ :index, :show ] do
      resources :monthly_updates, only: [ :index, :new, :create ]
    end
  end

  namespace :mentor do
    resource :dashboard, only: [ :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root to: "sessions#new"
end
```

- [ ] **Step 5: Run the spec — should still fail (no views yet)**

```bash
bundle exec rspec spec/requests/partner/startups_spec.rb
```

Expected: routing resolves, but template missing errors for the index/show actions.

- [ ] **Step 6: Create partner views**

Create `app/views/partner/startups/index.html.erb`:

```erb
<h1>My Startups</h1>
<% @startups.each do |startup| %>
  <p><%= link_to startup.name, partner_startup_path(startup) %></p>
<% end %>
```

Create `app/views/partner/startups/show.html.erb`:

```erb
<h1><%= @startup.name %></h1>
<p><%= link_to "Monthly Updates", partner_startup_monthly_updates_path(@startup) %></p>
```

Create `app/views/partner/monthly_updates/index.html.erb`:

```erb
<h1>Monthly Updates — <%= @startup.name %></h1>
<p><%= link_to "Add Update", new_partner_startup_monthly_update_path(@startup) %></p>
<% @monthly_updates.each do |update| %>
  <div>
    <p>Status: <%= update.status %></p>
    <p>Submitted: <%= update.created_at.strftime("%B %d, %Y") %></p>
    <% if update.ai_summary.present? %>
      <p>Summary: <%= update.ai_summary %></p>
    <% end %>
  </div>
<% end %>
```

Create `app/views/partner/monthly_updates/new.html.erb`:

```erb
<h1>New Monthly Update — <%= @startup.name %></h1>
<%= form_with url: partner_startup_monthly_updates_path(@startup), multipart: true do |f| %>
  <p>
    <%= label_tag :transcript_file, "Upload transcript (.txt, max 5MB)" %>
    <%= file_field_tag :transcript_file, accept: ".txt" %>
  </p>
  <%= f.submit "Upload" %>
<% end %>
```

- [ ] **Step 7: Delete old mentor namespace controllers**

```bash
rm app/controllers/mentor/base_controller.rb
rm app/controllers/mentor/startups_controller.rb
rm app/controllers/mentor/monthly_updates_controller.rb
rmdir app/controllers/mentor
```

- [ ] **Step 8: Delete old mentor namespace views**

```bash
rm app/views/mentor/startups/index.html.erb
rm app/views/mentor/startups/show.html.erb
rm app/views/mentor/monthly_updates/index.html.erb
rm app/views/mentor/monthly_updates/new.html.erb
rmdir app/views/mentor/startups
rmdir app/views/mentor/monthly_updates
```

- [ ] **Step 9: Run the spec**

```bash
bundle exec rspec spec/requests/partner/startups_spec.rb
```

Expected: all 5 examples pass.

- [ ] **Step 10: Commit**

```bash
git add app/controllers/partner/ app/views/partner/ config/routes.rb spec/requests/partner/
git commit -m "feat: rename mentor namespace to partner for partner_mentor users"
```

---

## Task 6: Create mentor namespace for independent_mentor users

**Files:**
- Create: `app/controllers/mentor/base_controller.rb`
- Create: `app/controllers/mentor/dashboard_controller.rb`
- Create: `app/views/mentor/dashboard/show.html.erb`
- Create: `spec/requests/mentor/dashboard_spec.rb`

- [ ] **Step 1: Write the failing request spec**

Create `spec/requests/mentor/dashboard_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "Mentor::Dashboard", type: :request do
  describe "GET /mentor/dashboard" do
    it "redirects unauthenticated users to sign in" do
      get mentor_dashboard_path
      expect(response).to redirect_to(new_session_path)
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

    it "returns 200 for independent_mentor users" do
      sign_in(create(:user, :independent_mentor))
      get mentor_dashboard_path
      expect(response).to have_http_status(:ok)
    end
  end
end
```

- [ ] **Step 2: Run the spec to confirm failure**

```bash
bundle exec rspec spec/requests/mentor/dashboard_spec.rb
```

Expected: routing error — `mentor_dashboard_path` undefined (routes not added yet).

- [ ] **Step 3: Create the mentor base controller**

Create `app/controllers/mentor/base_controller.rb`:

```ruby
class Mentor::BaseController < ApplicationController
  before_action :require_independent_mentor!

  private

  def require_independent_mentor!
    redirect_to root_path unless Current.session.user.independent_mentor?
  end
end
```

- [ ] **Step 4: Create the dashboard controller**

Create `app/controllers/mentor/dashboard_controller.rb`:

```ruby
class Mentor::DashboardController < Mentor::BaseController
  def show
  end
end
```

- [ ] **Step 5: Create the dashboard view**

Create `app/views/mentor/dashboard/show.html.erb`:

```erb
<h1>Mentor Dashboard</h1>
```

- [ ] **Step 6: Run the spec**

```bash
bundle exec rspec spec/requests/mentor/dashboard_spec.rb
```

Expected: all 4 examples pass (routes are already in place from Task 5, Step 4).

- [ ] **Step 7: Run the full spec suite to confirm no regressions**

```bash
bundle exec rspec
```

Expected: all specs pass.

- [ ] **Step 8: Commit**

```bash
git add app/controllers/mentor/ app/views/mentor/dashboard/ spec/requests/mentor/
git commit -m "feat: add mentor namespace with dashboard for independent_mentor users"
```
