# Mentor Basic Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a mentor onboarding flow — public applicant form, approval model method that creates a User + MentorCard and emails a password-setup link, and data model additions to support mentor/startup assignment.

**Architecture:** New models (MentorCard, MentorRequest) are introduced alongside additive User and Startup migrations. MentorRequest#approve uses a transaction to atomically create the User, MentorCard, and enqueue the password-reset email. The existing PasswordsController and PasswordsMailer are reused without modification.

**Tech Stack:** Rails 8.1, SQLite, RSpec 8, FactoryBot 6

---

## File Map

**Create:**
- `db/migrate/*_add_fields_to_users.rb` — first_name, last_name, mentor_matcher_status
- `db/migrate/*_create_mentor_cards.rb`
- `db/migrate/*_create_mentor_requests.rb`
- `db/migrate/*_add_mentor_to_startups.rb` — mentor_id, mentor_matcher_id
- `app/models/mentor_card.rb`
- `app/models/mentor_request.rb`
- `app/controllers/mentor_requests_controller.rb`
- `app/views/mentor_requests/new.html.erb`
- `spec/models/mentor_card_spec.rb`
- `spec/models/mentor_request_spec.rb`
- `spec/requests/mentor_requests_spec.rb`
- `spec/factories/mentor_cards.rb`
- `spec/factories/mentor_requests.rb`

**Modify:**
- `app/models/user.rb` — add mentor role, mentor_matcher_status enum, has_one :mentor_card
- `app/models/startup.rb` — add belongs_to :mentor, belongs_to :mentor_matcher
- `config/routes.rb` — add mentor_requests routes
- `db/seeds.rb` — add mentor seeds
- `spec/factories/users.rb` — add mentor trait
- `spec/models/user_spec.rb` — add mentor enum tests

---

## Task 1: Add fields to User

**Files:**
- Create: `db/migrate/*_add_fields_to_users.rb`
- Modify: `app/models/user.rb`
- Modify: `spec/models/user_spec.rb`
- Modify: `spec/factories/users.rb`

- [ ] **Step 1: Write the failing model tests**

Replace `spec/models/user_spec.rb` content:

```ruby
require 'rails_helper'

RSpec.describe User, type: :model do
  describe "enums" do
    it "includes mentor as a valid role" do
      expect(User.roles).to include("mentor")
    end

    it "includes not_participated as default mentor_matcher_status" do
      user = build(:user, :mentor)
      expect(user.mentor_matcher_status).to eq("not_participated")
    end

    it "accepts active and inactive mentor_matcher_status" do
      user = build(:user, :mentor, mentor_matcher_status: :active)
      expect(user.mentor_matcher_status).to eq("active")
    end
  end
end
```

- [ ] **Step 2: Add mentor trait to user factory**

In `spec/factories/users.rb`:

```ruby
FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password" }
    password_confirmation { "password" }
    role { "founder" }

    trait :mentor do
      sequence(:email_address) { |n| "mentor#{n}@example.com" }
      role { "mentor" }
      first_name { "Jane" }
      last_name { "Doe" }
    end
  end
end
```

- [ ] **Step 3: Run tests to confirm they fail**

```bash
bundle exec rspec spec/models/user_spec.rb --format documentation
```

Expected: FAIL — `undefined method 'mentor_matcher_status'`

- [ ] **Step 4: Generate migration**

```bash
bin/rails generate migration AddFieldsToUsers first_name:string last_name:string mentor_matcher_status:string
```

- [ ] **Step 5: Edit the migration to set default and null constraint on mentor_matcher_status**

Open the generated file in `db/migrate/` and make it match:

```ruby
class AddFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :first_name, :string
    add_column :users, :last_name, :string
    add_column :users, :mentor_matcher_status, :string, default: "not_participated", null: false
  end
end
```

- [ ] **Step 6: Run the migration**

```bash
bin/rails db:migrate
```

- [ ] **Step 7: Update User model**

Replace `app/models/user.rb`:

```ruby
class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :startup_requests, dependent: :destroy
  has_many :startups, dependent: :destroy
  has_one :mentor_card, foreign_key: :mentor_id, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  enum :role, { founder: "founder", mentor: "mentor" }
  enum :mentor_matcher_status, {
    not_participated: "not_participated",
    active: "active",
    inactive: "inactive"
  }
end
```

- [ ] **Step 8: Run tests to confirm they pass**

```bash
bundle exec rspec spec/models/user_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 9: Commit**

```bash
git add db/migrate/*_add_fields_to_users.rb app/models/user.rb spec/models/user_spec.rb spec/factories/users.rb
git commit -m "feat: add mentor role, name fields, and mentor_matcher_status to User"
```

---

## Task 2: Create MentorCard model

**Files:**
- Create: `db/migrate/*_create_mentor_cards.rb`
- Create: `app/models/mentor_card.rb`
- Create: `spec/factories/mentor_cards.rb`
- Create: `spec/models/mentor_card_spec.rb`

- [ ] **Step 1: Write the failing model spec**

Create `spec/models/mentor_card_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe MentorCard, type: :model do
  describe "associations" do
    it "belongs to a mentor User" do
      mentor = create(:user, :mentor)
      card = MentorCard.create!(mentor: mentor, participation_format: :time_on_equity)
      expect(card.mentor).to eq(mentor)
    end

    it "is accessible from the User as mentor_card" do
      mentor = create(:user, :mentor)
      card = MentorCard.create!(mentor: mentor, participation_format: :time_on_equity)
      expect(mentor.mentor_card).to eq(card)
    end
  end

  describe "enums" do
    it "accepts all participation_format values" do
      expect(MentorCard.participation_formats.keys).to match_array(
        %w[time_on_equity resources_on_equity time_and_money unknown]
      )
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

```bash
bundle exec rspec spec/models/mentor_card_spec.rb --format documentation
```

Expected: FAIL — `uninitialized constant MentorCard`

- [ ] **Step 3: Generate migration**

```bash
bin/rails generate migration CreateMentorCards mentor_id:integer:index current_position:string participation_format:string expertise:text recommended_by:string
```

- [ ] **Step 4: Edit migration to add foreign key and null constraint on mentor_id**

```ruby
class CreateMentorCards < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_cards do |t|
      t.integer :mentor_id, null: false
      t.string :current_position
      t.string :participation_format
      t.text :expertise
      t.string :recommended_by
      t.timestamps
    end
    add_index :mentor_cards, :mentor_id
    add_foreign_key :mentor_cards, :users, column: :mentor_id
  end
end
```

- [ ] **Step 5: Run the migration**

```bash
bin/rails db:migrate
```

- [ ] **Step 6: Create MentorCard model**

Create `app/models/mentor_card.rb`:

```ruby
class MentorCard < ApplicationRecord
  belongs_to :mentor, class_name: "User"

  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
end
```

- [ ] **Step 7: Create MentorCard factory**

Create `spec/factories/mentor_cards.rb`:

```ruby
FactoryBot.define do
  factory :mentor_card do
    association :mentor, factory: [:user, :mentor]
    current_position { "Partner at Example VC" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling and go-to-market" }
    recommended_by { "John Smith" }
  end
end
```

- [ ] **Step 8: Run tests to confirm they pass**

```bash
bundle exec rspec spec/models/mentor_card_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 9: Commit**

```bash
git add db/migrate/*_create_mentor_cards.rb app/models/mentor_card.rb spec/models/mentor_card_spec.rb spec/factories/mentor_cards.rb
git commit -m "feat: add MentorCard model"
```

---

## Task 3: Create MentorRequest model

**Files:**
- Create: `db/migrate/*_create_mentor_requests.rb`
- Create: `app/models/mentor_request.rb`
- Create: `spec/factories/mentor_requests.rb`
- Create: `spec/models/mentor_request_spec.rb`

- [ ] **Step 1: Write the failing model spec**

Create `spec/models/mentor_request_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe MentorRequest, type: :model do
  describe "defaults" do
    it "sets status to not_approved" do
      request = MentorRequest.new
      expect(request.status).to eq("not_approved")
    end
  end

  describe "enums" do
    it "accepts all participation_format values" do
      expect(MentorRequest.participation_formats.keys).to match_array(
        %w[time_on_equity resources_on_equity time_and_money unknown]
      )
    end

    it "accepts not_approved and approved statuses" do
      expect(MentorRequest.statuses.keys).to match_array(%w[not_approved approved])
    end
  end

  describe "validations" do
    it "is invalid without first_name" do
      request = build(:mentor_request, first_name: nil)
      expect(request).not_to be_valid
    end

    it "is invalid without last_name" do
      request = build(:mentor_request, last_name: nil)
      expect(request).not_to be_valid
    end

    it "is invalid without email_address" do
      request = build(:mentor_request, email_address: nil)
      expect(request).not_to be_valid
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

```bash
bundle exec rspec spec/models/mentor_request_spec.rb --format documentation
```

Expected: FAIL — `uninitialized constant MentorRequest`

- [ ] **Step 3: Generate migration**

```bash
bin/rails generate migration CreateMentorRequests first_name:string last_name:string email_address:string telegram:string current_position:string participation_format:string expertise:text recommended_by:string status:string
```

- [ ] **Step 4: Edit migration to set default and null constraint on status**

```ruby
class CreateMentorRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_requests do |t|
      t.string :first_name
      t.string :last_name
      t.string :email_address
      t.string :telegram
      t.string :current_position
      t.string :participation_format
      t.text :expertise
      t.string :recommended_by
      t.string :status, default: "not_approved", null: false
      t.timestamps
    end
  end
end
```

- [ ] **Step 5: Run the migration**

```bash
bin/rails db:migrate
```

- [ ] **Step 6: Create MentorRequest model**

Create `app/models/mentor_request.rb`:

```ruby
class MentorRequest < ApplicationRecord
  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
  enum :status, { not_approved: "not_approved", approved: "approved" }

  validates :first_name, :last_name, :email_address, presence: true
end
```

- [ ] **Step 7: Create MentorRequest factory**

Create `spec/factories/mentor_requests.rb`:

```ruby
FactoryBot.define do
  factory :mentor_request do
    sequence(:email_address) { |n| "applicant#{n}@example.com" }
    first_name { "Jane" }
    last_name { "Doe" }
    telegram { "@janedoe" }
    current_position { "CTO at ACME" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling" }
    recommended_by { "John Smith" }
    status { "not_approved" }
  end
end
```

- [ ] **Step 8: Run tests to confirm they pass**

```bash
bundle exec rspec spec/models/mentor_request_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 9: Commit**

```bash
git add db/migrate/*_create_mentor_requests.rb app/models/mentor_request.rb spec/models/mentor_request_spec.rb spec/factories/mentor_requests.rb
git commit -m "feat: add MentorRequest model with validations"
```

---

## Task 4: Add mentor associations to Startup

**Files:**
- Create: `db/migrate/*_add_mentor_to_startups.rb`
- Modify: `app/models/startup.rb`

- [ ] **Step 1: Write the failing test**

Add to `spec/models/mentor_request_spec.rb` (at the bottom, inside the `RSpec.describe` block — actually add a new file to keep things clean):

Create `spec/models/startup_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe Startup, type: :model do
  describe "mentor associations" do
    let(:mentor) { create(:user, :mentor) }
    let(:startup) { create(:startup) }

    it "can have a mentor assigned" do
      startup.update!(mentor: mentor)
      expect(startup.reload.mentor).to eq(mentor)
    end

    it "can have a mentor_matcher assigned" do
      startup.update!(mentor_matcher: mentor)
      expect(startup.reload.mentor_matcher).to eq(mentor)
    end

    it "does not require a mentor" do
      expect(startup.mentor).to be_nil
    end

    it "does not require a mentor_matcher" do
      expect(startup.mentor_matcher).to be_nil
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

```bash
bundle exec rspec spec/models/startup_spec.rb --format documentation
```

Expected: FAIL — `undefined method 'mentor='`

- [ ] **Step 3: Generate migration**

```bash
bin/rails generate migration AddMentorToStartups mentor_id:integer:index mentor_matcher_id:integer:index
```

- [ ] **Step 4: Edit migration to add foreign keys**

```ruby
class AddMentorToStartups < ActiveRecord::Migration[8.1]
  def change
    add_column :startups, :mentor_id, :integer
    add_column :startups, :mentor_matcher_id, :integer
    add_index :startups, :mentor_id
    add_index :startups, :mentor_matcher_id
    add_foreign_key :startups, :users, column: :mentor_id
    add_foreign_key :startups, :users, column: :mentor_matcher_id
  end
end
```

- [ ] **Step 5: Run the migration**

```bash
bin/rails db:migrate
```

- [ ] **Step 6: Update Startup model**

In `app/models/startup.rb`, add the two associations after `belongs_to :startup_request`:

```ruby
class Startup < ApplicationRecord
  belongs_to :user
  belongs_to :startup_request
  belongs_to :mentor, class_name: "User", optional: true
  belongs_to :mentor_matcher, class_name: "User", optional: true

  enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                    saas: "saas", marketplace: "marketplace", other: "other" }
  enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
  enum :tracking_status, { created: "created", ai_reviewed: "ai_reviewed",
                           reviewed: "reviewed", mentor_assigned: "mentor_assigned" }

  store_accessor :request_data, :team_users, :round, :assessment, :goal,
                                :mrr, :clients_count, :main_question

  validates :team_users, :round, :assessment, :goal,
            :mrr, :clients_count, :main_question, presence: true
end
```

- [ ] **Step 7: Run tests to confirm they pass**

```bash
bundle exec rspec spec/models/startup_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 8: Commit**

```bash
git add db/migrate/*_add_mentor_to_startups.rb app/models/startup.rb spec/models/startup_spec.rb
git commit -m "feat: add mentor and mentor_matcher associations to Startup"
```

---

## Task 5: Implement MentorRequest#approve

**Files:**
- Modify: `app/models/mentor_request.rb`
- Modify: `spec/models/mentor_request_spec.rb`

- [ ] **Step 1: Write the failing tests**

Add to `spec/models/mentor_request_spec.rb` (inside the `RSpec.describe MentorRequest` block):

```ruby
describe "#approve" do
  subject(:mentor_request) { create(:mentor_request) }

  it "creates a mentor User with the request's name and email" do
    expect { mentor_request.approve }.to change(User, :count).by(1)
    user = User.find_by(email_address: mentor_request.email_address)
    expect(user.role).to eq("mentor")
    expect(user.first_name).to eq(mentor_request.first_name)
    expect(user.last_name).to eq(mentor_request.last_name)
  end

  it "creates a MentorCard linked to the new user" do
    expect { mentor_request.approve }.to change(MentorCard, :count).by(1)
    user = User.find_by(email_address: mentor_request.email_address)
    card = user.mentor_card
    expect(card.current_position).to eq(mentor_request.current_position)
    expect(card.participation_format).to eq(mentor_request.participation_format)
    expect(card.expertise).to eq(mentor_request.expertise)
    expect(card.recommended_by).to eq(mentor_request.recommended_by)
  end

  it "sends a password reset email to the new user" do
    mailer = instance_double(ActionMailer::MessageDelivery, deliver_later: true)
    allow(PasswordsMailer).to receive(:reset).and_return(mailer)
    mentor_request.approve
    expect(PasswordsMailer).to have_received(:reset).with(an_instance_of(User))
  end

  it "marks itself as approved" do
    mentor_request.approve
    expect(mentor_request.reload.status).to eq("approved")
  end

  it "rolls back all changes if user creation fails" do
    allow(User).to receive(:create!).and_raise(ActiveRecord::RecordInvalid.new(User.new))
    expect { mentor_request.approve }.to raise_error(ActiveRecord::RecordInvalid)
    expect(MentorCard.count).to eq(0)
    expect(mentor_request.reload.status).to eq("not_approved")
  end
end
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bundle exec rspec spec/models/mentor_request_spec.rb --format documentation
```

Expected: FAIL — `undefined method 'approve'`

- [ ] **Step 3: Implement MentorRequest#approve**

Update `app/models/mentor_request.rb`:

```ruby
class MentorRequest < ApplicationRecord
  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
  enum :status, { not_approved: "not_approved", approved: "approved" }

  validates :first_name, :last_name, :email_address, presence: true

  def approve
    transaction do
      user = User.create!(
        role: :mentor,
        email_address: email_address,
        first_name: first_name,
        last_name: last_name,
        password: SecureRandom.hex(16)
      )
      MentorCard.create!(
        mentor: user,
        current_position: current_position,
        participation_format: participation_format,
        expertise: expertise,
        recommended_by: recommended_by
      )
      PasswordsMailer.reset(user).deliver_later
      update!(status: :approved)
    end
  end
end
```

- [ ] **Step 4: Run tests to confirm they pass**

```bash
bundle exec rspec spec/models/mentor_request_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 5: Commit**

```bash
git add app/models/mentor_request.rb spec/models/mentor_request_spec.rb
git commit -m "feat: implement MentorRequest#approve with transactional user and card creation"
```

---

## Task 6: MentorRequestsController, routes, and view

**Files:**
- Modify: `config/routes.rb`
- Create: `app/controllers/mentor_requests_controller.rb`
- Create: `app/views/mentor_requests/new.html.erb`
- Create: `spec/requests/mentor_requests_spec.rb`

- [ ] **Step 1: Write the failing request spec**

Create `spec/requests/mentor_requests_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "MentorRequests", type: :request do
  describe "GET /mentor_requests/new" do
    it "returns 200 without authentication" do
      get new_mentor_request_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /mentor_requests" do
    let(:valid_params) do
      {
        mentor_request: {
          first_name: "Jane",
          last_name: "Doe",
          email_address: "jane@example.com",
          telegram: "@janedoe",
          current_position: "CTO at ACME",
          participation_format: "time_on_equity",
          expertise: "SaaS scaling",
          recommended_by: "John Smith"
        }
      }
    end

    it "creates a MentorRequest and redirects to the form" do
      expect { post mentor_requests_path, params: valid_params }.to change(MentorRequest, :count).by(1)
      expect(response).to redirect_to(new_mentor_request_path)
    end

    it "saves the request with status not_approved" do
      post mentor_requests_path, params: valid_params
      expect(MentorRequest.last.status).to eq("not_approved")
    end

    it "renders the form with unprocessable_entity on invalid params" do
      post mentor_requests_path, params: { mentor_request: { first_name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

```bash
bundle exec rspec spec/requests/mentor_requests_spec.rb --format documentation
```

Expected: FAIL — `No route matches [GET] "/mentor_requests/new"`

- [ ] **Step 3: Add route**

In `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  resource :profile, only: [:show], controller: :users
  resources :startup_requests, only: [:new, :create, :edit, :update]
  resources :startups, only: [:create, :show]
  resources :mentor_requests, only: [:new, :create]

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 4: Create MentorRequestsController**

Create `app/controllers/mentor_requests_controller.rb`:

```ruby
class MentorRequestsController < ApplicationController
  allow_unauthenticated_access

  def new
    @mentor_request = MentorRequest.new
  end

  def create
    @mentor_request = MentorRequest.new(mentor_request_params)
    if @mentor_request.save
      redirect_to new_mentor_request_path, notice: "Your application has been submitted. We will be in touch."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def mentor_request_params
    params.require(:mentor_request).permit(
      :first_name, :last_name, :email_address, :telegram,
      :current_position, :participation_format, :expertise, :recommended_by
    )
  end
end
```

- [ ] **Step 5: Create the form view**

Create `app/views/mentor_requests/new.html.erb`:

```erb
<h1>Apply to become a mentor</h1>

<% if notice %>
  <p><%= notice %></p>
<% end %>

<%= form_with model: @mentor_request do |f| %>
  <% if @mentor_request.errors.any? %>
    <div>
      <% @mentor_request.errors.full_messages.each do |msg| %>
        <p><%= msg %></p>
      <% end %>
    </div>
  <% end %>

  <div>
    <%= f.label :first_name %>
    <%= f.text_field :first_name %>
  </div>

  <div>
    <%= f.label :last_name %>
    <%= f.text_field :last_name %>
  </div>

  <div>
    <%= f.label :email_address, "Email" %>
    <%= f.email_field :email_address %>
  </div>

  <div>
    <%= f.label :telegram %>
    <%= f.text_field :telegram %>
  </div>

  <div>
    <%= f.label :current_position %>
    <%= f.text_field :current_position %>
  </div>

  <div>
    <%= f.label :participation_format %>
    <%= f.select :participation_format,
        MentorRequest.participation_formats.keys.map { |k| [k.humanize, k] },
        { include_blank: "Select format" } %>
  </div>

  <div>
    <%= f.label :expertise %>
    <%= f.text_area :expertise %>
  </div>

  <div>
    <%= f.label :recommended_by %>
    <%= f.text_field :recommended_by %>
  </div>

  <%= f.submit "Submit application" %>
<% end %>
```

- [ ] **Step 6: Run tests to confirm they pass**

```bash
bundle exec rspec spec/requests/mentor_requests_spec.rb --format documentation
```

Expected: all examples PASS

- [ ] **Step 7: Run full test suite to check for regressions**

```bash
bundle exec rspec --format documentation
```

Expected: all examples PASS

- [ ] **Step 8: Commit**

```bash
git add config/routes.rb app/controllers/mentor_requests_controller.rb app/views/mentor_requests/new.html.erb spec/requests/mentor_requests_spec.rb
git commit -m "feat: add MentorRequestsController with public new/create and confirmation redirect"
```

---

## Task 7: Seeds with mentor data

**Files:**
- Modify: `db/seeds.rb`

- [ ] **Step 1: Update seeds.rb**

Replace `db/seeds.rb`:

```ruby
User.find_or_create_by!(email_address: "admin@test.com") do |u|
  u.password = "12345678"
end

[
  {
    email_address: "mentor1@test.com",
    first_name: "Alice",
    last_name: "Chen",
    current_position: "Partner at Example Ventures",
    participation_format: "time_on_equity",
    expertise: "SaaS scaling and go-to-market strategy",
    recommended_by: "John Doe"
  },
  {
    email_address: "mentor2@test.com",
    first_name: "Bob",
    last_name: "Smith",
    current_position: "CTO at FinCo",
    participation_format: "time_and_money",
    expertise: "Fintech infrastructure and API design",
    recommended_by: "Jane Doe"
  },
  {
    email_address: "mentor3@test.com",
    first_name: "Carol",
    last_name: "Johnson",
    current_position: "COO at Marketplace Inc",
    participation_format: "resources_on_equity",
    expertise: "Marketplace dynamics and operations",
    recommended_by: nil
  }
].each do |attrs|
  mentor = User.find_or_create_by!(email_address: attrs[:email_address]) do |u|
    u.password = "12345678"
    u.role = :mentor
    u.first_name = attrs[:first_name]
    u.last_name = attrs[:last_name]
  end

  MentorCard.find_or_create_by!(mentor: mentor) do |card|
    card.current_position = attrs[:current_position]
    card.participation_format = attrs[:participation_format]
    card.expertise = attrs[:expertise]
    card.recommended_by = attrs[:recommended_by]
  end
end
```

- [ ] **Step 2: Run seeds to verify they work**

```bash
bin/rails db:seed
```

Expected: completes without errors

- [ ] **Step 3: Verify seed data**

```bash
bin/rails runner "puts User.mentor.count; puts MentorCard.count"
```

Expected:
```
3
3
```

- [ ] **Step 4: Commit**

```bash
git add db/seeds.rb
git commit -m "chore: seed mentor users with MentorCards"
```
