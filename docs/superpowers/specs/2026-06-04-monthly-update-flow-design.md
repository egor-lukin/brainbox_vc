# Monthly Update Flow — Design Spec

**Date:** 2026-06-04  
**Branch:** feat/introduce-monthly-update-flow

---

## Overview

Mentors submit a `.txt` transcript of a monthly call with their startup. An AI pipeline extracts a structured summary (risks, requests, hypotheses, next steps) and then matches each hypothesis to up to 5 relevant mentors, creating `MentorSuggestion` records.

---

## Data Model

### `MonthlyUpdate`

`app/models/monthly_update.rb`

- `belongs_to :startup`
- `has_many :mentor_suggestions`
- `status` enum: `created | agent_processing_started | agent_processing_completed | agent_processing_failed`, default `created`
- Columns:
  - `raw_transcript_text:text` — uploaded file content
  - `ai_raw_response:text` — raw LLM response stored for debugging
  - `ai_summary:text`
  - `ai_risks:json`
  - `ai_requests:json`
  - `ai_hypothesys:json` — intentional spelling, kept consistent throughout
  - `ai_next_steps:json`

### `MentorSuggestion`

`app/models/mentor_suggestion.rb`

- `belongs_to :monthly_update`
- `belongs_to :mentor, class_name: "User"`
- Columns:
  - `hypotheses:text`
  - `explanation:text`
  - `score:integer` — validated 0..100

### Changes to existing models

- `Startup`: add `has_many :monthly_updates`
- `User`: no change — `User.mentors` already works via existing `role` enum scope

---

## Routes & Controllers

```ruby
namespace :mentor do
  resources :startups, only: [:index, :show] do
    resources :monthly_updates, only: [:index, :new, :create]
  end
end
```

Resulting routes:
- `GET  /mentor/startups`                                    → `Mentor::StartupsController#index`
- `GET  /mentor/startups/:id`                               → `Mentor::StartupsController#show`
- `GET  /mentor/startups/:startup_id/monthly_updates`       → `Mentor::MonthlyUpdatesController#index`
- `GET  /mentor/startups/:startup_id/monthly_updates/new`   → `Mentor::MonthlyUpdatesController#new`
- `POST /mentor/startups/:startup_id/monthly_updates`       → `Mentor::MonthlyUpdatesController#create`

### `Mentor::BaseController`

`app/controllers/mentor/base_controller.rb` — inherits `ApplicationController`. Adds `before_action :require_mentor!` which checks `current_user.mentor?` and redirects to root otherwise. All mentor controllers inherit from this.

### `Mentor::StartupsController`

- `index`: renders `current_user.startups` with links to show page
- `show`: finds startup via `current_user.startups.find(params[:id])`

### `Mentor::MonthlyUpdatesController`

- Finds startup via `current_user.startups.find(params[:startup_id])` — double authorization (mentor check + ownership)
- `index`: renders `@startup.monthly_updates`
- `new`: renders form with a `.txt` file input (5MB max enforced via `validates :transcript_file, ...` or controller-level size check)
- `create`: reads uploaded file content into `raw_transcript_text`, creates `MonthlyUpdate`, enqueues `MonthlyUpdateSummarizationWorkflowJob`, redirects to index

---

## Workflow & Agents

### File Layout

```
app/
  workflows/
    monthly_update_summarization_workflow.rb
  jobs/workflows/
    monthly_update_summarization_workflow_job.rb
  agents/
    summarization_agent.rb
    matcher_agent.rb
  tools/
    suggest_mentor.rb
```

### `MonthlyUpdateSummarizationWorkflowJob`

`app/jobs/workflows/monthly_update_summarization_workflow_job.rb`

Thin wrapper:
```ruby
def perform(monthly_update_id)
  update = MonthlyUpdate.find(monthly_update_id)
  MonthlyUpdateSummarizationWorkflow.new(update: update).run
end
```

### `MonthlyUpdateSummarizationWorkflow#run`

`app/workflows/monthly_update_summarization_workflow.rb`

Sequence:
1. Set `monthly_update.status = :agent_processing_started`
2. Call `SummarizationAgent` with `raw_transcript_text` — returns parsed hash with keys `summary`, `risks`, `requests`, `hypothesys`, `next_steps`
3. Persist `ai_raw_response` + all `ai_*` fields on `monthly_update`
4. For each entry in `ai_hypothesys`: instantiate `MatcherAgent` with the hypothesis + `monthly_update`, call `run` — agent calls `SuggestMentor` tool up to 5 times
5. Set `monthly_update.status = :agent_processing_completed`
6. On unrescued exception: set status → `agent_processing_failed`, re-raise

### `SummarizationAgent`

`app/agents/summarization_agent.rb`

- Built with `ruby_llm`
- Uses structured output schema (ruby_llm schema DSL) to enforce JSON shape: `{ summary:, risks:, requests:, hypothesys:, next_steps: }`
- Returns parsed hash + raw response string

### `MatcherAgent`

`app/agents/matcher_agent.rb`

- Receives: hypothesis string, `monthly_update` instance
- Loads all `User.mentors` with their `MentorCard` data
- Passes mentor list as a cached system prompt (Anthropic prompt caching via ruby_llm)
- Equipped with `SuggestMentor` tool (initialized with `monthly_update`)
- Instructs LLM to call the tool up to 5 times for the best-matching mentors
- LLM calls `suggest_mentor` tool with `mentor_id`, `hypothesis`, `explanation`, `score`

### `SuggestMentor` tool

`app/tools/suggest_mentor.rb`

- `ruby_llm` tool subclass
- Initializer takes `monthly_update`
- Required LLM-provided params: `mentor_id:integer`, `hypothesis:string`, `explanation:string`, `score:integer` (0..100)
- On call: `User.mentors.find(mentor_id)` → `monthly_update.mentor_suggestions.create!(mentor:, hypotheses: hypothesis, explanation:, score:)`

---

## Error Handling

- Workflow wraps execution in rescue; on failure sets `agent_processing_failed` and re-raises so Active Job retry logic applies
- Controller-level: file size > 5MB returns unprocessable_entity
- `MentorSuggestion` creation failures inside the tool are not silently swallowed — they bubble up and trigger workflow failure handling

---

## Notes

- `ai_hypothesys` spelling is intentional — kept consistent with column names as specified
- No UI polish specified for views — minimal functional markup sufficient
- `User.mentors` scope: uses existing `enum :role` — `User.where(role: :mentor)` or `User.mentors`
