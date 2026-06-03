# Startup Creation Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a flow where founders draft a `StartupRequest`, save it incrementally, and submit it to create a tracked `Startup`.

**Architecture:** `StartupRequest` acts as a mutable draft; submission copies all fields into an immutable `Startup` record and marks the request as `:sent`. The `Startup#show` page renders with a dedicated `startup` layout. Authentication is already in place via `Authentication` concern + `Current.session`.

**Tech Stack:** Rails 8.1, SQLite3, RSpec (request specs), FactoryBot, I18n (Russian locale)

---

## File Map

| File | Action | Purpose |
|---|---|---|
| `Gemfile` | Modify | Add `factory_bot_rails` |
| `spec/rails_helper.rb` | Modify | Uncomment support dir loading |
| `spec/support/factory_bot.rb` | Create | Configure FactoryBot syntax methods |
| `spec/support/authentication_helpers.rb` | Create | `sign_in(user)` helper for request specs |
| `db/migrate/*_add_role_to_users.rb` | Create | Add `role` column to users |
| `db/migrate/*_create_startup_requests.rb` | Create | StartupRequest table |
| `db/migrate/*_create_startups.rb` | Create | Startup table |
| `app/models/user.rb` | Modify | Add `role` enum + associations |
| `app/models/startup_request.rb` | Create | Draft model with enums + store_accessor |
| `app/models/startup.rb` | Create | Submitted startup model with validations |
| `spec/factories/users.rb` | Create | User factory |
| `spec/factories/startup_requests.rb` | Create | StartupRequest factory with `:with_all_fields` trait |
| `spec/factories/startups.rb` | Create | Startup factory |
| `config/routes.rb` | Modify | Add profile, startup_requests, startups routes |
| `config/application.rb` | Modify | Set `default_locale = :ru` |
| `config/locales/ru.yml` | Create | All Russian strings via t() |
| `app/controllers/startup_requests_controller.rb` | Create | new, create, edit, update |
| `app/controllers/startups_controller.rb` | Create | create, show (startup layout) |
| `app/controllers/users_controller.rb` | Create | show (profile) |
| `app/views/startup_requests/new.html.erb` | Create | New draft form page |
| `app/views/startup_requests/edit.html.erb` | Create | Edit draft form page |
| `app/views/startup_requests/_form.html.erb` | Create | Shared form partial with Save + Send buttons |
| `app/views/startups/show.html.erb` | Create | Startup dashboard page |
| `app/views/layouts/startup.html.erb` | Create | Dedicated startup layout |
| `app/views/users/show.html.erb` | Create | Profile page listing requests + startups |
| `spec/requests/startup_requests_spec.rb` | Create | Request specs for StartupRequestsController |
| `spec/requests/startups_spec.rb` | Create | Request specs for StartupsController |
| `spec/requests/users_spec.rb` | Create | Request specs for UsersController |

---

## Task 1: FactoryBot Setup

**Files:**
- Modify: `Gemfile`
- Modify: `spec/rails_helper.rb`
- Create: `spec/support/factory_bot.rb`
- Create: `spec/support/authentication_helpers.rb`

- [ ] **Step 1: Add factory_bot_rails to Gemfile**

  In the `group :development, :test` block, add after `gem "rspec-rails"`:

  ```ruby
  gem "factory_bot_rails", "~> 6.4"
  ```

- [ ] **Step 2: Install the gem**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle install
  ```

  Expected: `Bundle complete!` with no errors.

- [ ] **Step 3: Uncomment support dir loading in rails_helper**

  In `spec/rails_helper.rb`, find the commented-out glob line and uncomment it:

  ```ruby
  Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }
  ```

- [ ] **Step 4: Create FactoryBot support file**

  Create `spec/support/factory_bot.rb`:

  ```ruby
  RSpec.configure do |config|
    config.include FactoryBot::Syntax::Methods
  end
  ```

- [ ] **Step 5: Create authentication helpers support file**

  Create `spec/support/authentication_helpers.rb`:

  ```ruby
  module AuthenticationHelpers
    def sign_in(user)
      session_record = user.sessions.create!(user_agent: "RSpec", ip_address: "127.0.0.1")
      cookies.signed[:session_id] = session_record.id
    end
  end

  RSpec.configure do |config|
    config.include AuthenticationHelpers, type: :request
  end
  ```

- [ ] **Step 6: Verify RSpec loads without errors**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec --dry-run 2>&1 | head -20
  ```

  Expected: No `LoadError`, just pending examples or `0 examples`.

- [ ] **Step 7: Commit**

  ```bash
  git add Gemfile Gemfile.lock spec/rails_helper.rb spec/support/factory_bot.rb spec/support/authentication_helpers.rb
  git commit -m "chore: add factory_bot_rails and configure test support files"
  ```

---

## Task 2: User Model — Role Column + Associations

**Files:**
- Create: `db/migrate/TIMESTAMP_add_role_to_users.rb`
- Modify: `app/models/user.rb`
- Create: `spec/factories/users.rb`

- [ ] **Step 1: Generate migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails generate migration AddRoleToUsers role:string
  ```

  Expected: Creates `db/migrate/TIMESTAMP_add_role_to_users.rb`.

- [ ] **Step 2: Edit migration to set default and not-null**

  Open the generated migration and replace its `change` body:

  ```ruby
  def change
    add_column :users, :role, :string, default: "founder", null: false
  end
  ```

- [ ] **Step 3: Run migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails db:migrate
  ```

  Expected: `AddRoleToUsers: migrated`.

- [ ] **Step 4: Update User model**

  Replace `app/models/user.rb` entirely:

  ```ruby
  class User < ApplicationRecord
    has_secure_password
    has_many :sessions, dependent: :destroy
    has_many :startup_requests, dependent: :destroy
    has_many :startups, dependent: :destroy

    normalizes :email_address, with: ->(e) { e.strip.downcase }

    enum :role, { founder: "founder" }
  end
  ```

- [ ] **Step 5: Create User factory**

  Create `spec/factories/users.rb`:

  ```ruby
  FactoryBot.define do
    factory :user do
      sequence(:email_address) { |n| "user#{n}@example.com" }
      password { "password" }
      password_confirmation { "password" }
      role { "founder" }
    end
  end
  ```

- [ ] **Step 6: Verify factory works**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails runner "require 'factory_bot_rails'; FactoryBot.find_definitions; u = FactoryBot.create(:user); puts u.inspect"
  ```

  Expected: Prints a User record with `role: "founder"`.

- [ ] **Step 7: Commit**

  ```bash
  git add db/migrate/ db/schema.rb app/models/user.rb spec/factories/users.rb
  git commit -m "feat: add role column to users and founder associations"
  ```

---

## Task 3: StartupRequest Model + Migration + Factory

**Files:**
- Create: `db/migrate/TIMESTAMP_create_startup_requests.rb`
- Create: `app/models/startup_request.rb`
- Create: `spec/factories/startup_requests.rb`

- [ ] **Step 1: Generate migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails generate migration CreateStartupRequests
  ```

- [ ] **Step 2: Write migration body**

  Replace the generated migration `change` body:

  ```ruby
  def change
    create_table :startup_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :site
      t.string :description
      t.string :industry
      t.string :stage
      t.json :request_data
      t.string :status, default: "not_sent", null: false
      t.timestamps
    end
  end
  ```

- [ ] **Step 3: Run migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails db:migrate
  ```

  Expected: `CreateStartupRequests: migrated`.

- [ ] **Step 4: Create StartupRequest model**

  Create `app/models/startup_request.rb`:

  ```ruby
  class StartupRequest < ApplicationRecord
    belongs_to :user

    enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                      saas: "saas", marketplace: "marketplace", other: "other" }
    enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
    enum :status, { not_sent: "not_sent", sent: "sent" }

    store_accessor :request_data, :team_users, :round, :assessment, :goal,
                                  :mrr, :clients_count, :main_question
  end
  ```

- [ ] **Step 5: Create StartupRequest factory**

  Create `spec/factories/startup_requests.rb`:

  ```ruby
  FactoryBot.define do
    factory :startup_request do
      association :user
      name { "My Startup" }
      site { "https://example.com" }
      description { "A great startup" }
      industry { "saas" }
      stage { "pre_seed" }
      status { "not_sent" }
      request_data { {} }

      trait :with_all_fields do
        request_data do
          {
            "team_users" => "Alice, Bob",
            "round" => "1M",
            "assessment" => "10M",
            "goal" => "Expand to EU",
            "mrr" => "50000",
            "clients_count" => "100",
            "main_question" => "How to scale?"
          }
        end
      end
    end
  end
  ```

- [ ] **Step 6: Smoke test factory**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails runner "require 'factory_bot_rails'; FactoryBot.find_definitions; sr = FactoryBot.create(:startup_request, :with_all_fields); puts sr.team_users"
  ```

  Expected: `Alice, Bob`.

- [ ] **Step 7: Commit**

  ```bash
  git add db/migrate/ db/schema.rb app/models/startup_request.rb spec/factories/startup_requests.rb
  git commit -m "feat: add StartupRequest model with enums and store_accessor"
  ```

---

## Task 4: Startup Model + Migration + Factory

**Files:**
- Create: `db/migrate/TIMESTAMP_create_startups.rb`
- Create: `app/models/startup.rb`
- Create: `spec/factories/startups.rb`

- [ ] **Step 1: Generate migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails generate migration CreateStartups
  ```

- [ ] **Step 2: Write migration body**

  Replace the generated migration `change` body:

  ```ruby
  def change
    create_table :startups do |t|
      t.references :user, null: false, foreign_key: true
      t.references :startup_request, null: false, foreign_key: true
      t.string :name
      t.string :site
      t.string :description
      t.string :industry
      t.string :stage
      t.json :request_data
      t.string :tracking_status, default: "created", null: false
      t.timestamps
    end
  end
  ```

- [ ] **Step 3: Run migration**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails db:migrate
  ```

  Expected: `CreateStartups: migrated`.

- [ ] **Step 4: Create Startup model**

  Create `app/models/startup.rb`:

  ```ruby
  class Startup < ApplicationRecord
    belongs_to :user
    belongs_to :startup_request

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

- [ ] **Step 5: Create Startup factory**

  Create `spec/factories/startups.rb`:

  ```ruby
  FactoryBot.define do
    factory :startup do
      association :user
      association :startup_request, factory: [:startup_request, :with_all_fields]
      name { "My Startup" }
      site { "https://example.com" }
      description { "A great startup" }
      industry { "saas" }
      stage { "pre_seed" }
      tracking_status { "created" }
      request_data do
        {
          "team_users" => "Alice, Bob",
          "round" => "1M",
          "assessment" => "10M",
          "goal" => "Expand to EU",
          "mrr" => "50000",
          "clients_count" => "100",
          "main_question" => "How to scale?"
        }
      end
    end
  end
  ```

- [ ] **Step 6: Smoke test factory**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails runner "require 'factory_bot_rails'; FactoryBot.find_definitions; s = FactoryBot.create(:startup); puts s.tracking_status"
  ```

  Expected: `created`.

- [ ] **Step 7: Commit**

  ```bash
  git add db/migrate/ db/schema.rb app/models/startup.rb spec/factories/startups.rb
  git commit -m "feat: add Startup model with validations and store_accessor"
  ```

---

## Task 5: Routes + I18n

**Files:**
- Modify: `config/routes.rb`
- Modify: `config/application.rb`
- Create: `config/locales/ru.yml`

- [ ] **Step 1: Update routes**

  Replace `config/routes.rb` entirely:

  ```ruby
  Rails.application.routes.draw do
    resource :session
    resources :passwords, param: :token

    resource :profile, only: [:show], controller: :users
    resources :startup_requests, only: [:new, :create, :edit, :update]
    resources :startups, only: [:create, :show]

    get "up" => "rails/health#show", as: :rails_health_check
  end
  ```

- [ ] **Step 2: Verify routes**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails routes | grep -E "profile|startup"
  ```

  Expected output includes:
  ```
  profile GET    /profile(.:format)              users#show
  new_startup_request GET    /startup_requests/new(.:format) startup_requests#new
  startup_requests POST   /startup_requests(.:format)     startup_requests#create
  edit_startup_request GET    /startup_requests/:id/edit(.:format) startup_requests#edit
  startup_request PATCH  /startup_requests/:id(.:format) startup_requests#update
  startups POST   /startups(.:format)             startups#create
  startup GET    /startups/:id(.:format)         startups#show
  ```

- [ ] **Step 3: Set default locale in application.rb**

  In `config/application.rb`, inside the `class Application < Rails::Application` block, add:

  ```ruby
  config.i18n.default_locale = :ru
  ```

- [ ] **Step 4: Create Russian locale file**

  Create `config/locales/ru.yml`:

  ```yaml
  ru:
    startup_requests:
      new:
        title: "Новая заявка"
      edit:
        title: "Редактировать заявку"
      form:
        basic_info: "Основная информация"
        name: "Название"
        site: "Сайт"
        description: "Описание"
        industry: "Отрасль"
        stage: "Стадия"
        team: "Команда"
        team_users: "Участники команды"
        investment: "Инвестиции"
        round: "Раунд"
        assessment: "Оценка"
        goal: "Цель"
        metrics: "Метрики"
        mrr: "MRR"
        clients_count: "Количество клиентов"
        main_question: "Главный вопрос"
        save: "Сохранить"
        send: "Отправить"
    startups:
      show:
        tracking_status: "Статус"
        nav:
          dashboard: "Дашборд"
          pulse: "Пульс"
          calendar: "Календарь"
          tasks: "Задачи"
          metrics: "Метрики"
    users:
      show:
        startup_requests: "Мои заявки"
        startups: "Мои стартапы"
        edit: "Редактировать"
        show: "Просмотр"
    enums:
      industry:
        fintech: "Финтех"
        edtech: "Эдтех"
        healthtech: "Хелстех"
        saas: "SaaS"
        marketplace: "Маркетплейс"
        other: "Другое"
      stage:
        pre_seed: "Pre-Seed"
        seed: "Seed"
        series_a: "Series A"
      tracking_status:
        created: "Создан"
        ai_reviewed: "Проверен AI"
        reviewed: "Проверен"
        mentor_assigned: "Назначен ментор"
    activerecord:
      errors:
        models:
          startup:
            attributes:
              team_users:
                blank: "не может быть пустым"
              round:
                blank: "не может быть пустым"
              assessment:
                blank: "не может быть пустым"
              goal:
                blank: "не может быть пустым"
              mrr:
                blank: "не может быть пустым"
              clients_count:
                blank: "не может быть пустым"
              main_question:
                blank: "не может быть пустым"
  ```

- [ ] **Step 5: Verify locale loads**

  ```bash
  cd /home/azx/dev/brainbox_vc && bin/rails runner "puts I18n.t('startup_requests.form.save')"
  ```

  Expected: `Сохранить`.

- [ ] **Step 6: Commit**

  ```bash
  git add config/routes.rb config/application.rb config/locales/ru.yml
  git commit -m "feat: add routes for startup flow and Russian i18n locale"
  ```

---

## Task 6: StartupRequests Feature (TDD)

**Files:**
- Create: `spec/requests/startup_requests_spec.rb`
- Create: `app/controllers/startup_requests_controller.rb`
- Create: `app/views/startup_requests/new.html.erb`
- Create: `app/views/startup_requests/edit.html.erb`
- Create: `app/views/startup_requests/_form.html.erb`

- [ ] **Step 1: Write request spec**

  Create `spec/requests/startup_requests_spec.rb`:

  ```ruby
  require 'rails_helper'

  RSpec.describe "StartupRequests", type: :request do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    describe "GET /startup_requests/new" do
      context "when unauthenticated" do
        it "redirects to sign in" do
          get new_startup_request_path
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "returns 200" do
          get new_startup_request_path
          expect(response).to have_http_status(:ok)
        end
      end
    end

    describe "POST /startup_requests" do
      context "when unauthenticated" do
        it "redirects to sign in" do
          post startup_requests_path, params: { startup_request: { name: "Test" } }
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "creates a draft with status not_sent and redirects to edit" do
          post startup_requests_path, params: { startup_request: { name: "Test Startup", industry: "saas", stage: "pre_seed" } }
          startup_request = user.startup_requests.last
          expect(startup_request.status).to eq("not_sent")
          expect(response).to redirect_to(edit_startup_request_path(startup_request))
        end
      end
    end

    describe "GET /startup_requests/:id/edit" do
      let(:startup_request) { create(:startup_request, user: user) }
      let(:other_request) { create(:startup_request, user: other_user) }

      context "when unauthenticated" do
        it "redirects to sign in" do
          get edit_startup_request_path(startup_request)
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "returns 200 for own request" do
          get edit_startup_request_path(startup_request)
          expect(response).to have_http_status(:ok)
        end

        it "returns 404 for another user's request" do
          get edit_startup_request_path(other_request)
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    describe "PATCH /startup_requests/:id" do
      let(:startup_request) { create(:startup_request, user: user) }
      let(:other_request) { create(:startup_request, user: other_user) }

      context "when unauthenticated" do
        it "redirects to sign in" do
          patch startup_request_path(startup_request), params: { startup_request: { name: "Updated" } }
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "updates the draft and redirects to edit" do
          patch startup_request_path(startup_request), params: { startup_request: { name: "Updated Name" } }
          expect(startup_request.reload.name).to eq("Updated Name")
          expect(response).to redirect_to(edit_startup_request_path(startup_request))
        end

        it "returns 404 for another user's request" do
          patch startup_request_path(other_request), params: { startup_request: { name: "Updated" } }
          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end
  ```

- [ ] **Step 2: Run spec to confirm all fail**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/startup_requests_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: Multiple failures mentioning `uninitialized constant StartupRequestsController` or routing errors.

- [ ] **Step 3: Create StartupRequestsController**

  Create `app/controllers/startup_requests_controller.rb`:

  ```ruby
  class StartupRequestsController < ApplicationController
    before_action :set_startup_request, only: [:edit, :update]

    def new
      @startup_request = Current.session.user.startup_requests.build
    end

    def create
      @startup_request = Current.session.user.startup_requests.build(startup_request_params)
      if @startup_request.save
        redirect_to edit_startup_request_path(@startup_request)
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @startup_request.update(startup_request_params)
        redirect_to edit_startup_request_path(@startup_request)
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def set_startup_request
      @startup_request = Current.session.user.startup_requests.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      head :not_found
    end

    def startup_request_params
      params.require(:startup_request).permit(
        :name, :site, :description, :industry, :stage,
        :team_users, :round, :assessment, :goal, :mrr, :clients_count, :main_question
      )
    end
  end
  ```

- [ ] **Step 4: Create new view**

  Create `app/views/startup_requests/new.html.erb`:

  ```erb
  <h1><%= t("startup_requests.new.title") %></h1>
  <%= render "form", startup_request: @startup_request %>
  ```

- [ ] **Step 5: Create edit view**

  Create `app/views/startup_requests/edit.html.erb`:

  ```erb
  <h1><%= t("startup_requests.edit.title") %></h1>
  <%= render "form", startup_request: @startup_request %>
  ```

- [ ] **Step 6: Create form partial**

  Create `app/views/startup_requests/_form.html.erb`:

  ```erb
  <%= form_with model: startup_request do |f| %>
    <% if startup_request.errors.any? %>
      <div>
        <% startup_request.errors.full_messages.each do |msg| %>
          <p><%= msg %></p>
        <% end %>
      </div>
    <% end %>

    <h2><%= t("startup_requests.form.basic_info") %></h2>

    <%= f.label :name, t("startup_requests.form.name") %>
    <%= f.text_field :name %>

    <%= f.label :site, t("startup_requests.form.site") %>
    <%= f.text_field :site %>

    <%= f.label :description, t("startup_requests.form.description") %>
    <%= f.text_area :description %>

    <%= f.label :industry, t("startup_requests.form.industry") %>
    <%= f.select :industry,
        StartupRequest.industries.keys.map { |k| [t("enums.industry.#{k}"), k] },
        { include_blank: true } %>

    <%= f.label :stage, t("startup_requests.form.stage") %>
    <%= f.select :stage,
        StartupRequest.stages.keys.map { |k| [t("enums.stage.#{k}"), k] },
        { include_blank: true } %>

    <h2><%= t("startup_requests.form.team") %></h2>

    <%= f.label :team_users, t("startup_requests.form.team_users") %>
    <%= f.text_area :team_users %>

    <h2><%= t("startup_requests.form.investment") %></h2>

    <%= f.label :round, t("startup_requests.form.round") %>
    <%= f.text_field :round %>

    <%= f.label :assessment, t("startup_requests.form.assessment") %>
    <%= f.text_field :assessment %>

    <%= f.label :goal, t("startup_requests.form.goal") %>
    <%= f.text_field :goal %>

    <h2><%= t("startup_requests.form.metrics") %></h2>

    <%= f.label :mrr, t("startup_requests.form.mrr") %>
    <%= f.text_field :mrr %>

    <%= f.label :clients_count, t("startup_requests.form.clients_count") %>
    <%= f.text_field :clients_count %>

    <%= f.label :main_question, t("startup_requests.form.main_question") %>
    <%= f.text_area :main_question %>

    <%= f.submit t("startup_requests.form.save") %>

    <% if startup_request.persisted? %>
      <%= hidden_field_tag :startup_request_id, startup_request.id %>
      <%= button_tag t("startup_requests.form.send"),
          type: "submit",
          formaction: startups_path,
          formmethod: "post" %>
    <% else %>
      <%= button_tag t("startup_requests.form.send"), type: "submit", disabled: true %>
    <% end %>
  <% end %>
  ```

- [ ] **Step 7: Run spec and confirm all pass**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/startup_requests_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: All examples pass (`0 failures`).

- [ ] **Step 8: Commit**

  ```bash
  git add app/controllers/startup_requests_controller.rb \
          app/views/startup_requests/ \
          spec/requests/startup_requests_spec.rb
  git commit -m "feat: add StartupRequests controller and views with request specs"
  ```

---

## Task 7: Startups Feature (TDD)

**Files:**
- Create: `spec/requests/startups_spec.rb`
- Create: `app/controllers/startups_controller.rb`
- Create: `app/views/startups/show.html.erb`
- Create: `app/views/layouts/startup.html.erb`

- [ ] **Step 1: Write request spec**

  Create `spec/requests/startups_spec.rb`:

  ```ruby
  require 'rails_helper'

  RSpec.describe "Startups", type: :request do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    describe "POST /startups" do
      let(:startup_request) { create(:startup_request, :with_all_fields, user: user) }
      let(:other_request) { create(:startup_request, :with_all_fields, user: other_user) }

      context "when unauthenticated" do
        it "redirects to sign in" do
          post startups_path, params: { startup_request_id: startup_request.id }
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "creates a startup, marks request as sent, and redirects to show" do
          post startups_path, params: { startup_request_id: startup_request.id }
          startup = user.startups.last
          expect(startup).to be_present
          expect(startup_request.reload.status).to eq("sent")
          expect(response).to redirect_to(startup_path(startup))
        end

        it "renders unprocessable_entity when required request_data fields are missing" do
          empty_request = create(:startup_request, user: user, request_data: {})
          post startups_path, params: { startup_request_id: empty_request.id }
          expect(response).to have_http_status(:unprocessable_entity)
        end

        it "returns 404 for another user's startup_request" do
          post startups_path, params: { startup_request_id: other_request.id }
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    describe "GET /startups/:id" do
      let(:startup) { create(:startup, user: user) }
      let(:other_startup) { create(:startup, user: other_user) }

      context "when unauthenticated" do
        it "redirects to sign in" do
          get startup_path(startup)
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "returns 200 and includes tracking_status" do
          get startup_path(startup)
          expect(response).to have_http_status(:ok)
          expect(response.body).to include("created")
        end

        it "returns 404 for another user's startup" do
          get startup_path(other_startup)
          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end
  ```

- [ ] **Step 2: Run spec to confirm all fail**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/startups_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: Multiple failures (uninitialized constant StartupsController or similar).

- [ ] **Step 3: Create startup layout**

  Create `app/views/layouts/startup.html.erb`:

  ```erb
  <!DOCTYPE html>
  <html>
    <head>
      <title>Brainbox VC</title>
      <meta name="viewport" content="width=device-width,initial-scale=1">
      <%= stylesheet_link_tag "application" %>
      <%= javascript_importmap_tags %>
      <%= csrf_meta_tags %>
    </head>
    <body>
      <%= yield %>
    </body>
  </html>
  ```

- [ ] **Step 4: Create StartupsController**

  Create `app/controllers/startups_controller.rb`:

  ```ruby
  class StartupsController < ApplicationController
    layout "startup", only: [:show]

    def create
      startup_request = Current.session.user.startup_requests.find(params[:startup_request_id])
      @startup = Startup.new(
        user: Current.session.user,
        startup_request: startup_request,
        name: startup_request.name,
        site: startup_request.site,
        description: startup_request.description,
        industry: startup_request.industry,
        stage: startup_request.stage,
        team_users: startup_request.team_users,
        round: startup_request.round,
        assessment: startup_request.assessment,
        goal: startup_request.goal,
        mrr: startup_request.mrr,
        clients_count: startup_request.clients_count,
        main_question: startup_request.main_question
      )
      if @startup.save
        startup_request.update!(status: :sent)
        redirect_to startup_path(@startup)
      else
        @startup_request = startup_request
        render "startup_requests/edit", status: :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotFound
      head :not_found
    end

    def show
      @startup = Current.session.user.startups.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      head :not_found
    end
  end
  ```

- [ ] **Step 5: Create startup show view**

  Create `app/views/startups/show.html.erb`:

  ```erb
  <h1><%= @startup.name %></h1>
  <p><%= t("startups.show.tracking_status") %>: <%= @startup.tracking_status %></p>

  <nav>
    <span><%= t("startups.show.nav.dashboard") %></span>
    <span><%= t("startups.show.nav.pulse") %></span>
    <span><%= t("startups.show.nav.calendar") %></span>
    <span><%= t("startups.show.nav.tasks") %></span>
    <span><%= t("startups.show.nav.metrics") %></span>
  </nav>
  ```

- [ ] **Step 6: Run spec and confirm all pass**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/startups_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: All examples pass (`0 failures`).

- [ ] **Step 7: Commit**

  ```bash
  git add app/controllers/startups_controller.rb \
          app/views/startups/ \
          app/views/layouts/startup.html.erb \
          spec/requests/startups_spec.rb
  git commit -m "feat: add Startups controller with startup layout and request specs"
  ```

---

## Task 8: Users/Profile Feature (TDD)

**Files:**
- Create: `spec/requests/users_spec.rb`
- Create: `app/controllers/users_controller.rb`
- Create: `app/views/users/show.html.erb`

- [ ] **Step 1: Write request spec**

  Create `spec/requests/users_spec.rb`:

  ```ruby
  require 'rails_helper'

  RSpec.describe "Users", type: :request do
    let(:user) { create(:user) }

    describe "GET /profile" do
      context "when unauthenticated" do
        it "redirects to sign in" do
          get profile_path
          expect(response).to redirect_to(new_session_path)
        end
      end

      context "when authenticated" do
        before { sign_in(user) }

        it "returns 200" do
          get profile_path
          expect(response).to have_http_status(:ok)
        end

        it "lists the user's startup_requests" do
          startup_request = create(:startup_request, user: user, name: "Draft Corp")
          get profile_path
          expect(response.body).to include("Draft Corp")
        end

        it "lists the user's startups" do
          startup = create(:startup, user: user, name: "Live Corp")
          get profile_path
          expect(response.body).to include("Live Corp")
        end
      end
    end
  end
  ```

- [ ] **Step 2: Run spec to confirm all fail**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/users_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: Multiple failures (uninitialized constant UsersController or routing error).

- [ ] **Step 3: Create UsersController**

  Create `app/controllers/users_controller.rb`:

  ```ruby
  class UsersController < ApplicationController
    def show
      @startup_requests = Current.session.user.startup_requests
      @startups = Current.session.user.startups
    end
  end
  ```

- [ ] **Step 4: Create users show view**

  Create `app/views/users/show.html.erb`:

  ```erb
  <h2><%= t("users.show.startup_requests") %></h2>
  <% @startup_requests.each do |sr| %>
    <div>
      <span><%= sr.name %></span>
      <%= link_to t("users.show.edit"), edit_startup_request_path(sr) %>
    </div>
  <% end %>

  <h2><%= t("users.show.startups") %></h2>
  <% @startups.each do |s| %>
    <div>
      <span><%= s.name %></span>
      <%= link_to t("users.show.show"), startup_path(s) %>
    </div>
  <% end %>
  ```

- [ ] **Step 5: Run spec and confirm all pass**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec spec/requests/users_spec.rb --format documentation 2>&1 | tail -20
  ```

  Expected: All examples pass (`0 failures`).

- [ ] **Step 6: Run the full test suite**

  ```bash
  cd /home/azx/dev/brainbox_vc && bundle exec rspec --format documentation 2>&1 | tail -30
  ```

  Expected: All examples pass, `0 failures`.

- [ ] **Step 7: Commit**

  ```bash
  git add app/controllers/users_controller.rb \
          app/views/users/ \
          spec/requests/users_spec.rb
  git commit -m "feat: add Users profile controller and view with request specs"
  ```
