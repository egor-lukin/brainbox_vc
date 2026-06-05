# StartupRequest: Add Missing Form Fields & Style Improvements

**Date:** 2026-06-05
**Scope:** Add 12 new fields to `startup_request.request_data`, update the form view, update validations, and improve form styling.

---

## Background

The startup application form (qf1–qf17) has a defined field spec. Currently only 5 of 17 fields are implemented. This spec covers adding the 12 missing fields and reorganizing the form to match the spec order.

---

## Missing Fields

All new fields live in the `request_data` JSONB column via `store_accessor`.

| Code | Key | Type | Required | Constraint |
|------|-----|------|----------|------------|
| qf1 | `founder_name` | string | yes | — |
| qf2 | `age` | string (numeric input) | yes | — |
| qf3 | `city` | string | yes | — |
| qf4 | `previous_job` | string | no | max 25 chars |
| qf5 | `strengths` | string | yes | max 90 chars |
| qf6 | `achievements` | string (textarea) | yes | — |
| qf7 | `experience_years` | string (numeric input) | no | — |
| qf10 | `launch_date` | string | no | placeholder "мм/гггг" |
| qf13 | `team_size` | string (numeric input) | no | — |
| qf14 | `is_part_time` | string ("true"/"false" via checkbox) | no | — |
| qf15 | `current_results` | string (textarea) | yes | — |
| qf16 | `help_needed` | string (textarea) | yes | — |

All `request_data` values are stored as strings (JSONB with `store_accessor` behavior in Rails).

---

## Existing Fields Kept

These remain unchanged:
- Columns: `name` (qf8), `site` (qf9), `description` (qf12), `industry` (qf11), `stage`
- request_data: `team_users`, `round`, `assessment`, `goal`, `mrr`, `clients_count`, `main_question` (qf17)

---

## Model Changes

### `store_accessor` additions
```ruby
store_accessor :request_data,
  :founder_name, :age, :city, :previous_job, :strengths,
  :achievements, :experience_years, :launch_date,
  :team_size, :is_part_time, :current_results, :help_needed,
  # existing:
  :team_users, :round, :assessment, :goal, :mrr, :clients_count, :main_question
```

### Validations to add
```ruby
validates :founder_name, :age, :city, :strengths, :achievements,
          :current_results, :help_needed, presence: true
```

### Length validations
```ruby
validates :previous_job, length: { maximum: 25 }, allow_blank: true
validates :strengths, length: { maximum: 90 }
```

---

## Controller Changes

`startup_request_params` permit list expands to include all new keys:
```ruby
params.require(:startup_request).permit(
  :name, :site, :description, :industry, :stage,
  :founder_name, :age, :city, :previous_job, :strengths,
  :achievements, :experience_years, :launch_date,
  :team_size, :is_part_time, :current_results, :help_needed,
  :round, :assessment, :goal, :mrr, :clients_count, :main_question,
  team_users: [:first_name, :last_name]
)
```

---

## Form Sections (reorganized)

### Section 1: О вас
- qf1: founder_name (text, required)
- qf2: age (number, required)
- qf3: city (text, required)
- qf4: previous_job (text, optional, hint: max 25 chars)
- qf5: strengths (text, required, hint: max 90 chars)
- qf6: achievements (textarea, required)
- qf7: experience_years (number, optional)

### Section 2: О проекте
- qf8: name (text, required)
- qf9: site (url, optional)
- qf10: launch_date (text, optional, placeholder: мм/гггг)
- qf11: industry (select, required)
- qf12: description (textarea, required)
- qf13: team_size (number, optional)
- qf14: is_part_time (checkbox, optional)

### Section 3: Результаты и потребности
- qf15: current_results (textarea, required)
- qf16: help_needed (textarea, required)
- qf17: main_question (textarea, required)

### Section 4: Инвестиции (existing, kept)
- stage (select)
- round, assessment, goal (text fields)
- mrr, clients_count (text fields)
- team_users (textarea)

---

## Style Improvements

1. **Wider form container**: `max-width` increases from 480px → 680px
2. **Required field indicator**: labels for required fields show `*` suffix
3. **Character-count hints**: small hint text below qf4 (max 25) and qf5 (max 90) inputs
4. **Placeholders**: launch_date gets placeholder "мм/гггг"; site gets "https://..."
5. **Checkbox styling**: `is_part_time` uses inline flex layout (checkbox + label side by side)
6. **Section headers**: eyebrow text style already exists; keep consistent spacing (margin: 24px 0 20px)

---

## Locale (ru.yml) Additions

New keys under `startup_requests.form`:
```yaml
founder_name: "Фамилия и Имя"
age: "Возраст"
city: "Город"
previous_job: "Предыдущее место работы"
strengths: "Сильные стороны и компетенции"
achievements: "Достижения"
experience_years: "Предпринимательский опыт (лет)"
about_you: "О вас"
about_project: "О проекте"
results_and_needs: "Результаты и потребности"
launch_date: "Дата запуска проекта"
team_size: "Размер команды"
is_part_time: "Совмещаю проект с работой в найме"
current_results: "Текущие результаты"
help_needed: "Какая помощь нужна"
hints:
  previous_job: "до 25 знаков"
  strengths: "до 90 знаков"
```

---

## Factory Update

`spec/factories/startup_requests.rb` — update the `:with_all_fields` trait to include new fields.

---

## Out of Scope

- No database migration needed (all new fields go into existing `request_data` JSONB column)
- No changes to partner/mentor views that display requests
- No changes to AI review logic
