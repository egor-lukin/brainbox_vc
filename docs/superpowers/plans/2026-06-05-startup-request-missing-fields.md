# StartupRequest Missing Fields Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add 12 missing form fields to `StartupRequest#request_data`, reorganize the form into four labelled sections, and improve form styling.

**Architecture:** All new fields use the existing `request_data` JSONB column via Rails `store_accessor` — no migration needed. The form is reorganized to match the qf1–qf17 spec order. Style improvements are additive CSS changes to `forms.css`.

**Tech Stack:** Rails 8, RSpec, ERB, CSS custom properties (no JS required)

---

## File Map

| File | Change |
|------|--------|
| `app/models/startup_request.rb` | Add `store_accessor` fields, validations, length constraints |
| `app/controllers/startup_requests_controller.rb` | Expand `startup_request_params` permit list |
| `app/views/startup_requests/_form.html.erb` | Reorganize sections, add new fields, add hints/placeholders |
| `config/locales/ru.yml` | Add translation keys for new fields and section headers |
| `app/assets/stylesheets/forms.css` | Widen `.form-card`, add `.form-hint`, `.form-check` styles |
| `spec/models/startup_request_spec.rb` | New file — model validations |
| `spec/requests/startup_requests_spec.rb` | Update `valid_params` to include new required fields |
| `spec/factories/startup_requests.rb` | Update `:with_all_fields` trait |

---

## Task 1: Model — store_accessor and validations

**Files:**
- Modify: `app/models/startup_request.rb`
- Create: `spec/models/startup_request_spec.rb`

- [ ] **Step 1: Write failing model spec**

Create `spec/models/startup_request_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe StartupRequest, type: :model do
  describe "validations" do
    subject do
      build(:startup_request, request_data: {
        "founder_name" => "Ivan Ivanov",
        "age" => "30",
        "city" => "Moscow",
        "strengths" => "product, sales",
        "achievements" => "grew MRR to 100k",
        "current_results" => "MVP launched",
        "help_needed" => "mentorship",
        "team_users" => "Alice, Bob",
        "round" => "1M",
        "assessment" => "10M",
        "goal" => "Expand to EU",
        "mrr" => "50000",
        "clients_count" => "100",
        "main_question" => "How to scale?"
      })
    end

    it "is valid with all required fields" do
      expect(subject).to be_valid
    end

    it "requires founder_name" do
      subject.founder_name = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:founder_name]).to be_present
    end

    it "requires age" do
      subject.age = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:age]).to be_present
    end

    it "requires city" do
      subject.city = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:city]).to be_present
    end

    it "requires strengths" do
      subject.strengths = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:strengths]).to be_present
    end

    it "requires achievements" do
      subject.achievements = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:achievements]).to be_present
    end

    it "requires current_results" do
      subject.current_results = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:current_results]).to be_present
    end

    it "requires help_needed" do
      subject.help_needed = nil
      expect(subject).not_to be_valid
      expect(subject.errors[:help_needed]).to be_present
    end

    it "allows blank previous_job" do
      subject.previous_job = nil
      expect(subject).to be_valid
    end

    it "rejects previous_job longer than 25 chars" do
      subject.previous_job = "a" * 26
      expect(subject).not_to be_valid
      expect(subject.errors[:previous_job]).to be_present
    end

    it "accepts previous_job up to 25 chars" do
      subject.previous_job = "a" * 25
      expect(subject).to be_valid
    end

    it "rejects strengths longer than 90 chars" do
      subject.strengths = "a" * 91
      expect(subject).not_to be_valid
      expect(subject.errors[:strengths]).to be_present
    end

    it "accepts strengths up to 90 chars" do
      subject.strengths = "a" * 90
      expect(subject).to be_valid
    end
  end

  describe "store_accessor fields" do
    it "reads and writes founder_name" do
      r = StartupRequest.new
      r.founder_name = "Test"
      expect(r.founder_name).to eq("Test")
    end

    it "reads and writes is_part_time" do
      r = StartupRequest.new
      r.is_part_time = "true"
      expect(r.is_part_time).to eq("true")
    end
  end
end
```

- [ ] **Step 2: Run spec to confirm it fails**

```bash
bundle exec rspec spec/models/startup_request_spec.rb --format documentation
```

Expected: multiple failures — `founder_name` undefined, validations missing.

- [ ] **Step 3: Update the model**

Replace `app/models/startup_request.rb` with:

```ruby
class StartupRequest < ApplicationRecord
  belongs_to :user, optional: true

  enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                    saas: "saas", marketplace: "marketplace", other: "other" }
  enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
  enum :status, { not_sent: "not_sent", sent: "sent" }

  store_accessor :request_data,
    :founder_name, :age, :city, :previous_job, :strengths,
    :achievements, :experience_years, :launch_date,
    :team_size, :is_part_time, :current_results, :help_needed,
    :team_users, :round, :assessment, :goal,
    :mrr, :clients_count, :main_question

  validates :founder_name, :age, :city, :strengths, :achievements,
            :current_results, :help_needed, presence: true
  validates :team_users, :round, :assessment, :goal,
            :mrr, :clients_count, :main_question, presence: true

  validates :previous_job, length: { maximum: 25 }, allow_blank: true
  validates :strengths, length: { maximum: 90 }
end
```

- [ ] **Step 4: Run spec to confirm it passes**

```bash
bundle exec rspec spec/models/startup_request_spec.rb --format documentation
```

Expected: all green.

- [ ] **Step 5: Commit**

```bash
git add app/models/startup_request.rb spec/models/startup_request_spec.rb
git commit -m "feat: add missing store_accessor fields and validations to StartupRequest"
```

---

## Task 2: Controller — expand permitted params

**Files:**
- Modify: `app/controllers/startup_requests_controller.rb`
- Modify: `spec/requests/startup_requests_spec.rb`

- [ ] **Step 1: Update the request spec's `valid_params`**

Replace the `let(:valid_params)` block in `spec/requests/startup_requests_spec.rb`:

```ruby
let(:valid_params) {
  {
    name: "Test Startup",
    site: "https://example.com",
    description: "description",
    industry: "saas",
    stage: "pre_seed",
    founder_name: "Ivan Ivanov",
    age: "30",
    city: "Moscow",
    strengths: "product",
    achievements: "grew MRR to 100k",
    current_results: "MVP launched",
    help_needed: "mentorship",
    team_users: [ { first_name: "Ivan", last_name: "Ivanov" } ],
    round: "1M",
    assessment: "10M",
    goal: "Expand to EU",
    mrr: "50000",
    clients_count: "100",
    main_question: "How to scale?"
  }
}
```

- [ ] **Step 2: Run existing request spec to confirm it still passes (or note current state)**

```bash
bundle exec rspec spec/requests/startup_requests_spec.rb --format documentation
```

Note current pass/fail before controller change.

- [ ] **Step 3: Update controller permitted params**

Replace `startup_request_params` in `app/controllers/startup_requests_controller.rb`:

```ruby
def startup_request_params
  params.require(:startup_request).permit(
    :name, :site, :description, :industry, :stage,
    :founder_name, :age, :city, :previous_job, :strengths,
    :achievements, :experience_years, :launch_date,
    :team_size, :is_part_time, :current_results, :help_needed,
    :round, :assessment, :goal, :mrr, :clients_count, :main_question,
    team_users: [ :first_name, :last_name ]
  )
end
```

- [ ] **Step 4: Run request spec to confirm it passes**

```bash
bundle exec rspec spec/requests/startup_requests_spec.rb --format documentation
```

Expected: all green.

- [ ] **Step 5: Commit**

```bash
git add app/controllers/startup_requests_controller.rb spec/requests/startup_requests_spec.rb
git commit -m "feat: expand startup_request permitted params to include new fields"
```

---

## Task 3: Factory update

**Files:**
- Modify: `spec/factories/startup_requests.rb`

- [ ] **Step 1: Update the factory**

Replace `spec/factories/startup_requests.rb`:

```ruby
FactoryBot.define do
  factory :startup_request do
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
          "founder_name" => "Ivan Ivanov",
          "age" => "30",
          "city" => "Moscow",
          "previous_job" => "Engineer at Corp",
          "strengths" => "product, sales, tech",
          "achievements" => "grew MRR to 100k",
          "experience_years" => "3",
          "launch_date" => "06/2024",
          "team_size" => "4",
          "is_part_time" => "false",
          "current_results" => "MVP launched, 50 paying clients",
          "help_needed" => "mentorship, investments",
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

- [ ] **Step 2: Run full model spec to confirm factory works**

```bash
bundle exec rspec spec/models/startup_request_spec.rb --format documentation
```

Expected: all green (factory is used in subject).

- [ ] **Step 3: Commit**

```bash
git add spec/factories/startup_requests.rb
git commit -m "feat: update startup_request factory with all new fields"
```

---

## Task 4: Locale — add translation keys

**Files:**
- Modify: `config/locales/ru.yml`

- [ ] **Step 1: Add new keys under `startup_requests.form`**

In `config/locales/ru.yml`, replace the `startup_requests:` → `form:` block with:

```yaml
  startup_requests:
    new:
      title: "Новая заявка"
    edit:
      title: "Редактировать заявку"
    form:
      about_you: "О вас"
      founder_name: "Фамилия и Имя"
      age: "Возраст"
      city: "Город"
      previous_job: "Прежнее место работы"
      strengths: "Сильные стороны и компетенции"
      achievements: "Достижения"
      experience_years: "Предпринимательский опыт (лет)"
      about_project: "О проекте"
      name: "Название проекта"
      site: "Сайт"
      launch_date: "Дата запуска"
      industry: "Категория бизнеса"
      description: "Что делает проект"
      team_size: "Размер команды"
      is_part_time: "Совмещаю проект с работой в найме"
      results_and_needs: "Результаты и потребности"
      current_results: "Текущие результаты"
      help_needed: "Какая помощь нужна"
      main_question: "Главный вызов"
      investment: "Инвестиции"
      stage: "Стадия"
      team: "Команда"
      team_users: "Участники команды"
      round: "Раунд"
      assessment: "Оценка"
      goal: "Цель"
      metrics: "Метрики"
      mrr: "MRR"
      clients_count: "Количество клиентов"
      basic_info: "Основная информация"
      hints:
        previous_job: "до 25 знаков"
        strengths: "до 90 знаков"
        launch_date: "мм/гггг"
      save: "Сохранить"
      send: "Отправить"
```

- [ ] **Step 2: Verify Rails loads the locale without errors**

```bash
bundle exec rails runner "puts I18n.t('startup_requests.form.founder_name')"
```

Expected output: `Фамилия и Имя`

- [ ] **Step 3: Commit**

```bash
git add config/locales/ru.yml
git commit -m "feat: add startup_request form translation keys for new fields"
```

---

## Task 5: Form — reorganize and add new fields

**Files:**
- Modify: `app/views/startup_requests/_form.html.erb`

- [ ] **Step 1: Replace the form partial**

Replace the full content of `app/views/startup_requests/_form.html.erb`:

```erb
<%= form_with model: startup_request do |f| %>
  <% if startup_request.errors.any? %>
    <div class="form-errors">
      <% startup_request.errors.full_messages.each do |msg| %>
        <p><%= msg %></p>
      <% end %>
    </div>
  <% end %>

  <%# ── Section 1: О вас ── %>
  <p class="eyebrow" style="margin-bottom:20px;"><%= t("startup_requests.form.about_you") %></p>

  <div class="form-group">
    <%= f.label :founder_name do %>
      <%= t("startup_requests.form.founder_name") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_field :founder_name %>
  </div>
  <div class="form-group">
    <%= f.label :age do %>
      <%= t("startup_requests.form.age") %> <span class="form-required">*</span>
    <% end %>
    <%= f.number_field :age, min: 10, max: 100 %>
  </div>
  <div class="form-group">
    <%= f.label :city do %>
      <%= t("startup_requests.form.city") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_field :city %>
  </div>
  <div class="form-group">
    <%= f.label :previous_job, t("startup_requests.form.previous_job") %>
    <%= f.text_field :previous_job, maxlength: 25 %>
    <span class="form-hint"><%= t("startup_requests.form.hints.previous_job") %></span>
  </div>
  <div class="form-group">
    <%= f.label :strengths do %>
      <%= t("startup_requests.form.strengths") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_field :strengths, maxlength: 90 %>
    <span class="form-hint"><%= t("startup_requests.form.hints.strengths") %></span>
  </div>
  <div class="form-group">
    <%= f.label :achievements do %>
      <%= t("startup_requests.form.achievements") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_area :achievements %>
  </div>
  <div class="form-group">
    <%= f.label :experience_years, t("startup_requests.form.experience_years") %>
    <%= f.number_field :experience_years, min: 0, max: 50 %>
  </div>

  <%# ── Section 2: О проекте ── %>
  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.about_project") %></p>

  <div class="form-group">
    <%= f.label :name do %>
      <%= t("startup_requests.form.name") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_field :name %>
  </div>
  <div class="form-group">
    <%= f.label :site, t("startup_requests.form.site") %>
    <%= f.url_field :site, placeholder: "https://..." %>
  </div>
  <div class="form-group">
    <%= f.label :launch_date, t("startup_requests.form.launch_date") %>
    <%= f.text_field :launch_date, placeholder: t("startup_requests.form.hints.launch_date") %>
  </div>
  <div class="form-group">
    <%= f.label :industry do %>
      <%= t("startup_requests.form.industry") %> <span class="form-required">*</span>
    <% end %>
    <%= f.select :industry,
        StartupRequest.industries.keys.map { |k| [t("enums.industry.#{k}"), k] },
        { include_blank: true } %>
  </div>
  <div class="form-group">
    <%= f.label :description do %>
      <%= t("startup_requests.form.description") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_area :description %>
  </div>
  <div class="form-group">
    <%= f.label :team_size, t("startup_requests.form.team_size") %>
    <%= f.number_field :team_size, min: 1 %>
  </div>
  <div class="form-check">
    <%= f.check_box :is_part_time, checked_value: "true", unchecked_value: "false" %>
    <%= f.label :is_part_time, t("startup_requests.form.is_part_time") %>
  </div>

  <%# ── Section 3: Результаты и потребности ── %>
  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.results_and_needs") %></p>

  <div class="form-group">
    <%= f.label :current_results do %>
      <%= t("startup_requests.form.current_results") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_area :current_results %>
  </div>
  <div class="form-group">
    <%= f.label :help_needed do %>
      <%= t("startup_requests.form.help_needed") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_area :help_needed %>
  </div>
  <div class="form-group">
    <%= f.label :main_question do %>
      <%= t("startup_requests.form.main_question") %> <span class="form-required">*</span>
    <% end %>
    <%= f.text_area :main_question %>
  </div>

  <%# ── Section 4: Инвестиции ── %>
  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.investment") %></p>

  <div class="form-group">
    <%= f.label :stage, t("startup_requests.form.stage") %>
    <%= f.select :stage,
        StartupRequest.stages.keys.map { |k| [t("enums.stage.#{k}"), k] },
        { include_blank: true } %>
  </div>
  <div class="form-group">
    <%= f.label :round, t("startup_requests.form.round") %>
    <%= f.text_field :round %>
  </div>
  <div class="form-group">
    <%= f.label :assessment, t("startup_requests.form.assessment") %>
    <%= f.text_field :assessment %>
  </div>
  <div class="form-group">
    <%= f.label :goal, t("startup_requests.form.goal") %>
    <%= f.text_field :goal %>
  </div>

  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.metrics") %></p>

  <div class="form-group">
    <%= f.label :mrr, t("startup_requests.form.mrr") %>
    <%= f.text_field :mrr %>
  </div>
  <div class="form-group">
    <%= f.label :clients_count, t("startup_requests.form.clients_count") %>
    <%= f.text_field :clients_count %>
  </div>

  <p class="eyebrow" style="margin: 24px 0 20px;"><%= t("startup_requests.form.team") %></p>

  <div class="form-group">
    <%= f.label :team_users, t("startup_requests.form.team_users") %>
    <%= f.text_area :team_users %>
  </div>

  <div class="flex gap-12 mt-24 flex-wrap">
    <%= f.submit t("startup_requests.form.save"), class: "btn btn-ghost" %>
    <% if startup_request.persisted? %>
      <%= hidden_field_tag :startup_request_id, startup_request.id %>
      <%= button_tag t("startup_requests.form.send"),
          type: "submit",
          formaction: startups_path,
          formmethod: "post",
          class: "btn btn-primary" %>
    <% else %>
      <%= button_tag t("startup_requests.form.send"),
          type: "submit",
          disabled: true,
          class: "btn btn-primary" %>
    <% end %>
  </div>
<% end %>
```

- [ ] **Step 2: Commit**

```bash
git add app/views/startup_requests/_form.html.erb
git commit -m "feat: reorganize startup_request form with all new fields in qf1-qf17 order"
```

---

## Task 6: Styles — form-card width, hints, checkbox

**Files:**
- Modify: `app/assets/stylesheets/forms.css`

- [ ] **Step 1: Update `forms.css`**

Add after the existing `.form-errors p:last-child` block (end of file), and update `.form-card` max-width:

In the `.form-card` rule, change `max-width: 480px` → `max-width: 680px`.

Then append to the end of `forms.css`:

```css
/* ── REQUIRED INDICATOR ── */
.form-required { color: #dc2626; margin-left: 2px; }

/* ── FIELD HINT ── */
.form-hint {
  font-size: 12px; color: var(--text-3); margin-top: 2px;
}

/* ── CHECKBOX ROW ── */
.form-check {
  display: flex; align-items: center; gap: 10px;
  margin-bottom: 16px;
}
.form-check input[type="checkbox"] {
  width: 18px; height: 18px; flex-shrink: 0;
  accent-color: var(--accent); cursor: pointer;
}
.form-check label {
  margin-bottom: 0; font-size: 14px; color: var(--text); cursor: pointer;
}
```

- [ ] **Step 2: Verify the CSS change for `.form-card`**

Open `app/assets/stylesheets/forms.css` and confirm the `.form-card` rule now reads:

```css
.form-card {
  max-width: 680px; margin: 48px auto; padding: 36px;
  background: var(--white); border: 1px solid var(--border);
  border-radius: var(--radius-lg); box-shadow: var(--shadow-md);
}
```

- [ ] **Step 3: Commit**

```bash
git add app/assets/stylesheets/forms.css
git commit -m "feat: widen form-card and add hint, required, checkbox styles"
```

---

## Task 7: Full test suite

- [ ] **Step 1: Run full spec suite**

```bash
bundle exec rspec --format documentation
```

Expected: all tests pass. If any failures, fix before proceeding.

- [ ] **Step 2: Run rubocop**

```bash
bundle exec rubocop --autocorrect
```

Expected: no offenses (or auto-corrected).

- [ ] **Step 3: Commit any rubocop fixes if needed**

```bash
git add -A
git commit -m "style: rubocop autocorrect"
```
