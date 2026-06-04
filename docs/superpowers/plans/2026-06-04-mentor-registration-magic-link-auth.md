# Mentor Registration & Magic Link Authentication Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Allow mentors to self-register via a public form and authenticate via magic link emails, replacing password-based login for the mentor onboarding flow.

**Architecture:** A public `MentorsController#show` acts as the registration landing page; on submit it creates a `User` with `role: :mentor` and `confirmation_status: :not_approved`, then emails a magic link. `Auth::MagicLinksController` handles the full magic link flow (request link, consume link). All tokens are generated/verified via the existing `User.generates_token_for(:magic_login)` Rails 7.1 API — no extra table needed.

**Tech Stack:** Rails 7.1 request specs (RSpec), FactoryBot, ActionMailer (deliver_later), `generates_token_for` / `find_by_token_for`

---

## File Map

**Create:**
- `db/migrate/<timestamp>_add_confirmation_status_to_users.rb` — add `confirmation_status` string column (the model enum exists; the DB column does not)
- `app/controllers/mentors_controller.rb` — `show` (registration page) + `create`
- `app/controllers/auth/magic_links_controller.rb` — `new`, `create`, `show`
- `app/mailers/auth/magic_link_mailer.rb` — sends magic link email
- `app/views/mentors/show.html.erb` — registration form
- `app/views/auth/magic_links/new.html.erb` — "request a new link" form
- `app/views/auth/magic_link_mailer/magic_link.html.erb` — HTML email body
- `app/views/auth/magic_link_mailer/magic_link.text.erb` — plain-text email body
- `spec/contollers/mentors_controller_spec.rb` — request specs for MentorsController
- `spec/controllers/auth/magic_links_controller_spec.rb` — request specs for Auth::MagicLinksController
- `spec/mailers/auth/magic_link_mailer_spec.rb` — mailer spec

**Modify:**
- `config/routes.rb` — add `resource :mentor` and `namespace :auth { resources :magic_links }`

---

## Task 1: Migration — add `confirmation_status` to users

The `User` model already declares `enum :confirmation_status` but the DB column is missing.

**Files:**
- Create: `db/migrate/<timestamp>_add_confirmation_status_to_users.rb`

- [ ] **Step 1: Generate the migration**

```bash
cd /path/to/app && rails generate migration AddConfirmationStatusToUsers confirmation_status:string
```

Expected output: `invoke  active_record` + a new file in `db/migrate/`.

- [ ] **Step 2: Open the generated migration and verify it looks like this**

```ruby
class AddConfirmationStatusToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :confirmation_status, :string, default: "not_approved", null: false
  end
end
```

Edit the generated file to add `default: "not_approved", null: false` if the generator didn't include them.

- [ ] **Step 3: Run the migration**

```bash
rails db:migrate
```

Expected: `== AddConfirmationStatusToUsers: migrated`

- [ ] **Step 4: Verify schema updated**

```bash
grep "confirmation_status" db/schema.rb
```

Expected: `t.string "confirmation_status", default: "not_approved", null: false`

- [ ] **Step 5: Commit**

```bash
git add db/migrate/ db/schema.rb
git commit -m "feat: add confirmation_status column to users"
```

---

## Task 2: Routes

**Files:**
- Modify: `config/routes.rb`

- [ ] **Step 1: Write a failing spec to verify route helpers exist**

Create `spec/controllers/mentors_controller_spec.rb` with just enough to fail on missing routes:

```ruby
require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  it "mentor_path exists" do
    expect(mentor_path).to eq("/mentor")
  end
end
```

- [ ] **Step 2: Run to confirm failure**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb -e "mentor_path exists"
```

Expected: `NoMethodError: undefined method 'mentor_path'`

- [ ] **Step 3: Add routes**

Edit `config/routes.rb` to add:

```ruby
Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  resource :profile, only: [ :show ], controller: :users
  resource :mentor, only: [ :show, :create ]                  # add this line

  namespace :auth do                                           # add this block
    resources :magic_links, only: [ :new, :create, :show ], param: :token
  end

  resources :startup_requests, only: [ :new, :create, :edit, :update ]
  resources :startups, only: [ :create, :show ]
  resources :mentor_requests, only: [ :new, :create ]

  namespace :mentor do
    resources :startups, only: [ :index, :show ] do
      resources :monthly_updates, only: [ :index, :new, :create ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root to: "sessions#new"
end
```

This gives:
- `GET  /mentor`                      → `mentors#show`   (helper: `mentor_path`)
- `POST /mentor`                      → `mentors#create`  (helper: `mentor_path`)
- `GET  /auth/magic_links/new`        → `auth/magic_links#new`   (helper: `new_auth_magic_link_path`)
- `POST /auth/magic_links`            → `auth/magic_links#create` (helper: `auth_magic_links_path`)
- `GET  /auth/magic_links/:token`     → `auth/magic_links#show`   (helper: `auth_magic_link_path(token: ...)`)

- [ ] **Step 4: Run to confirm route spec passes**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb -e "mentor_path exists"
```

Expected: PASS (routing helper resolves, controller missing error is fine for now)

- [ ] **Step 5: Commit**

```bash
git add config/routes.rb spec/controllers/mentors_controller_spec.rb
git commit -m "feat: add mentor and auth/magic_links routes"
```

---

## Task 3: Auth::MagicLinkMailer

Build the mailer before the controllers that use it so we can inject it as a dependency.

**Files:**
- Create: `app/mailers/auth/magic_link_mailer.rb`
- Create: `app/views/auth/magic_link_mailer/magic_link.html.erb`
- Create: `app/views/auth/magic_link_mailer/magic_link.text.erb`
- Create: `spec/mailers/auth/magic_link_mailer_spec.rb`

- [ ] **Step 1: Write the failing mailer spec**

Create `spec/mailers/auth/magic_link_mailer_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe Auth::MagicLinkMailer, type: :mailer do
  let(:user) { create(:user, :mentor) }

  describe "#magic_link" do
    let(:mail) { described_class.magic_link(user) }

    it "sends to the user's email address" do
      expect(mail.to).to eq([user.email_address])
    end

    it "has a subject" do
      expect(mail.subject).to eq("Sign in to BrainBox VC")
    end

    it "includes the magic link URL in the body" do
      token = user.generate_token_for(:magic_login)
      allow(user).to receive(:generate_token_for).with(:magic_login).and_return(token)
      expected_url = auth_magic_link_url(token: token)
      expect(mail.html_part.body.to_s).to include(expected_url)
    end
  end
end
```

- [ ] **Step 2: Run to confirm failure**

```bash
bundle exec rspec spec/mailers/auth/magic_link_mailer_spec.rb
```

Expected: `LoadError` or `NameError: uninitialized constant Auth::MagicLinkMailer`

- [ ] **Step 3: Create the mailer**

Create `app/mailers/auth/magic_link_mailer.rb`:

```ruby
class Auth::MagicLinkMailer < ApplicationMailer
  def magic_link(user)
    @user = user
    @magic_link_url = auth_magic_link_url(token: user.generate_token_for(:magic_login))
    mail to: user.email_address, subject: "Sign in to BrainBox VC"
  end
end
```

- [ ] **Step 4: Create the HTML view**

Create `app/views/auth/magic_link_mailer/magic_link.html.erb`:

```erb
<p>Hi <%= @user.first_name %>,</p>

<p>
  <%= link_to "Click here to sign in", @magic_link_url %>
</p>

<p>This link expires in 15 minutes. If you did not request this, you can ignore this email.</p>
```

- [ ] **Step 5: Create the text view**

Create `app/views/auth/magic_link_mailer/magic_link.text.erb`:

```erb
Hi <%= @user.first_name %>,

Sign in here: <%= @magic_link_url %>

This link expires in 15 minutes. If you did not request this, you can ignore this email.
```

- [ ] **Step 6: Run mailer specs to confirm they pass**

```bash
bundle exec rspec spec/mailers/auth/magic_link_mailer_spec.rb
```

Expected: all PASS

- [ ] **Step 7: Commit**

```bash
git add app/mailers/auth/ app/views/auth/magic_link_mailer/ spec/mailers/
git commit -m "feat: add Auth::MagicLinkMailer with magic link email"
```

---

## Task 4: MentorsController — `show` action

**Files:**
- Create: `app/controllers/mentors_controller.rb`
- Create: `app/views/mentors/show.html.erb`
- Modify: `spec/controllers/mentors_controller_spec.rb`

- [ ] **Step 1: Write the failing specs**

Replace the contents of `spec/controllers/mentors_controller_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  describe "GET /mentor" do
    it "returns 200 without authentication" do
      get mentor_path
      expect(response).to have_http_status(:ok)
    end

    it "redirects to profile when user is already signed in" do
      user = create(:user, :mentor)
      sign_in(user)
      get mentor_path
      expect(response).to redirect_to(profile_path)
    end
  end
end
```

- [ ] **Step 2: Run to confirm failure**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb -e "GET /mentor"
```

Expected: routing error or `AbstractController::ActionNotFound`

- [ ] **Step 3: Create the controller**

Create `app/controllers/mentors_controller.rb`:

```ruby
class MentorsController < ApplicationController
  allow_unauthenticated_access only: :show

  def show
    return redirect_to profile_path if authenticated?
    @user = User.new
  end
end
```

- [ ] **Step 4: Create the view**

Create `app/views/mentors/show.html.erb`:

```erb
<h1>Join as a Mentor</h1>

<% if notice %>
  <p><%= notice %></p>
<% end %>

<%= form_with url: mentor_path, scope: :user do |f| %>
  <div>
    <%= f.label :first_name %>
    <%= f.text_field :first_name, required: true %>
  </div>

  <div>
    <%= f.label :last_name %>
    <%= f.text_field :last_name, required: true %>
  </div>

  <div>
    <%= f.label :email_address, "Email" %>
    <%= f.email_field :email_address, required: true %>
  </div>

  <%= f.submit "Register as Mentor" %>
<% end %>
```

- [ ] **Step 5: Run specs to confirm they pass**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb -e "GET /mentor"
```

Expected: both examples PASS

- [ ] **Step 6: Commit**

```bash
git add app/controllers/mentors_controller.rb app/views/mentors/ spec/controllers/mentors_controller_spec.rb
git commit -m "feat: add MentorsController#show with registration form"
```

---

## Task 5: MentorsController — `create` action

**Files:**
- Modify: `app/controllers/mentors_controller.rb`
- Modify: `spec/controllers/mentors_controller_spec.rb`

- [ ] **Step 1: Add failing specs for POST /mentor**

Append to `spec/controllers/mentors_controller_spec.rb` (inside the `RSpec.describe` block):

```ruby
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

    it "creates a user with mentor role and not_approved status" do
      post mentor_path, params: valid_params
      user = User.last
      expect(user.role).to eq("mentor")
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
```

- [ ] **Step 2: Run to confirm failures**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb -e "POST /mentor"
```

Expected: `AbstractController::ActionNotFound: The action 'create' could not be found`

- [ ] **Step 3: Add `create` to the controller**

Edit `app/controllers/mentors_controller.rb`:

```ruby
class MentorsController < ApplicationController
  allow_unauthenticated_access only: :show

  def show
    return redirect_to profile_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(mentor_params)
    @user.role = :mentor
    @user.confirmation_status = :not_approved
    @user.password = SecureRandom.hex(32)

    if @user.save
      Auth::MagicLinkMailer.magic_link(@user).deliver_later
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

- [ ] **Step 4: Run specs to confirm they pass**

```bash
bundle exec rspec spec/controllers/mentors_controller_spec.rb
```

Expected: all examples PASS

- [ ] **Step 5: Commit**

```bash
git add app/controllers/mentors_controller.rb spec/controllers/mentors_controller_spec.rb
git commit -m "feat: add MentorsController#create — registers mentor and sends magic link"
```

---

## Task 6: Auth::MagicLinksController — `new` action

**Files:**
- Create: `app/controllers/auth/magic_links_controller.rb`
- Create: `app/views/auth/magic_links/new.html.erb`
- Create: `spec/controllers/auth/magic_links_spec.rb`

- [ ] **Step 1: Write the failing spec**

Create `spec/controllers/auth/magic_links_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe "Auth::MagicLinks", type: :request do
  describe "GET /auth/magic_links/new" do
    it "returns 200 without authentication" do
      get new_auth_magic_link_path
      expect(response).to have_http_status(:ok)
    end
  end
end
```

- [ ] **Step 2: Run to confirm failure**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb -e "GET /auth/magic_links/new"
```

Expected: routing error or `ActionController::RoutingError`

- [ ] **Step 3: Create the controller**

Create `app/controllers/auth/magic_links_controller.rb`:

```ruby
class Auth::MagicLinksController < ApplicationController
  allow_unauthenticated_access

  def new
  end
end
```

- [ ] **Step 4: Create the view**

Create `app/views/auth/magic_links/new.html.erb`:

```erb
<h1>Sign in with Magic Link</h1>

<% if notice %>
  <p><%= notice %></p>
<% end %>

<% if alert %>
  <p><%= alert %></p>
<% end %>

<%= form_with url: auth_magic_links_path do |f| %>
  <div>
    <%= f.label :email_address, "Email" %>
    <%= f.email_field :email_address, required: true, autofocus: true %>
  </div>

  <%= f.submit "Send magic link" %>
<% end %>
```

- [ ] **Step 5: Run to confirm it passes**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb -e "GET /auth/magic_links/new"
```

Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add app/controllers/auth/magic_links_controller.rb app/views/auth/magic_links/ spec/controllers/auth/magic_links_spec.rb
git commit -m "feat: add Auth::MagicLinksController#new"
```

---

## Task 7: Auth::MagicLinksController — `create` action

**Files:**
- Modify: `app/controllers/auth/magic_links_controller.rb`
- Modify: `spec/controllers/auth/magic_links_spec.rb`

- [ ] **Step 1: Add failing specs for POST /auth/magic_links**

Append to `spec/controllers/auth/magic_links_spec.rb` (inside the `RSpec.describe` block):

```ruby
  describe "POST /auth/magic_links" do
    let!(:user) { create(:user, :mentor) }

    it "sends magic link email when user exists" do
      expect { post auth_magic_links_path, params: { email_address: user.email_address } }
        .to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "redirects to new_auth_magic_link_path" do
      post auth_magic_links_path, params: { email_address: user.email_address }
      expect(response).to redirect_to(new_auth_magic_link_path)
    end

    it "redirects without error even when email is not registered" do
      post auth_magic_links_path, params: { email_address: "nobody@example.com" }
      expect(response).to redirect_to(new_auth_magic_link_path)
    end
  end
```

- [ ] **Step 2: Run to confirm failures**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb -e "POST /auth/magic_links"
```

Expected: `AbstractController::ActionNotFound: The action 'create' could not be found`

- [ ] **Step 3: Add `create` to the controller**

Edit `app/controllers/auth/magic_links_controller.rb`:

```ruby
class Auth::MagicLinksController < ApplicationController
  allow_unauthenticated_access

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])
    Auth::MagicLinkMailer.magic_link(user).deliver_later if user
    redirect_to new_auth_magic_link_path, notice: "If that email is registered, you will receive a sign-in link shortly."
  end
end
```

- [ ] **Step 4: Run to confirm they pass**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb
```

Expected: all examples PASS

- [ ] **Step 5: Commit**

```bash
git add app/controllers/auth/magic_links_controller.rb spec/controllers/auth/magic_links_spec.rb
git commit -m "feat: add Auth::MagicLinksController#create — send magic link email"
```

---

## Task 8: Auth::MagicLinksController — `show` action (consume token)

**Files:**
- Modify: `app/controllers/auth/magic_links_controller.rb`
- Modify: `spec/controllers/auth/magic_links_spec.rb`

- [ ] **Step 1: Add failing specs for GET /auth/magic_links/:token**

Append to `spec/controllers/auth/magic_links_spec.rb` (inside the `RSpec.describe` block):

```ruby
  describe "GET /auth/magic_links/:token" do
    let(:user) { create(:user, :mentor) }

    it "signs in the user and redirects to root when token is valid" do
      token = user.generate_token_for(:magic_login)
      get auth_magic_link_path(token: token)
      expect(response).to redirect_to(root_path)
      expect(user.sessions.count).to eq(1)
    end

    it "redirects to new_auth_magic_link_path when token is invalid" do
      get auth_magic_link_path(token: "bad-token")
      expect(response).to redirect_to(new_auth_magic_link_path)
    end

    it "redirects to new_auth_magic_link_path when token is expired" do
      token = nil
      travel_to(20.minutes.ago) { token = user.generate_token_for(:magic_login) }
      get auth_magic_link_path(token: token)
      expect(response).to redirect_to(new_auth_magic_link_path)
    end
  end
```

- [ ] **Step 2: Run to confirm failures**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb -e "GET /auth/magic_links/:token"
```

Expected: `AbstractController::ActionNotFound: The action 'show' could not be found`

- [ ] **Step 3: Add `show` to the controller**

Edit `app/controllers/auth/magic_links_controller.rb`:

```ruby
class Auth::MagicLinksController < ApplicationController
  allow_unauthenticated_access

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])
    Auth::MagicLinkMailer.magic_link(user).deliver_later if user
    redirect_to new_auth_magic_link_path, notice: "If that email is registered, you will receive a sign-in link shortly."
  end

  def show
    user = User.find_by_token_for(:magic_login, params[:token])
    if user
      start_new_session_for(user)
      redirect_to after_authentication_url
    else
      redirect_to new_auth_magic_link_path, alert: "The link has expired or is invalid. Please request a new one."
    end
  end
end
```

- [ ] **Step 4: Run all specs to confirm they pass**

```bash
bundle exec rspec spec/controllers/auth/magic_links_spec.rb
```

Expected: all examples PASS

- [ ] **Step 5: Run the full test suite to catch regressions**

```bash
bundle exec rspec
```

Expected: all green

- [ ] **Step 6: Commit**

```bash
git add app/controllers/auth/magic_links_controller.rb spec/controllers/auth/magic_links_spec.rb
git commit -m "feat: add Auth::MagicLinksController#show — consume magic link and sign in user"
```

---

## Self-Review Checklist

| Spec requirement | Task that implements it |
|---|---|
| `mentors#show` renders without auth | Task 4 |
| `mentors#show` redirects authenticated user to `/profile` | Task 4 |
| `mentors#show` renders form for POST `mentors#create` | Task 4 |
| `mentors#create` creates user with `role: mentor, confirmation_status: not_approved` | Task 5 |
| `mentors#create` sends magic link email | Task 5 |
| `auth/magic_links#show` signs in user when token valid | Task 8 |
| `auth/magic_links#show` redirects to `#new` when token invalid | Task 8 |
| `auth/magic_links#new` renders form with email field | Task 6 |
| `auth/magic_links#new` has button to POST `#create` | Task 6 |
| `auth/magic_links#create` finds user, sends email | Task 7 |
| `User.generates_token_for(:magic_login)` / `find_by_token_for` used | Tasks 3, 7, 8 |
| `Auth::MagicLinkMailer` sends link to user email | Task 3 |
| Specs for all controllers | Tasks 4, 5, 6, 7, 8 |
| `confirmation_status` column added to DB | Task 1 |
