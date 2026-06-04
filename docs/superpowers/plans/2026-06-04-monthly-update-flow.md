# Monthly Update Flow — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the monthly update flow: mentor uploads a `.txt` transcript, AI pipeline summarizes it and matches each hypothesis to up to 5 mentors, creating `MentorSuggestion` records.

**Architecture:** Workflow class (`app/workflows/`) orchestrates two ruby_llm agents (summarization + matcher); job in `app/jobs/workflows/` is a thin wrapper. Controllers live under a `mentor` namespace with a shared base controller for role authorization. New directories (`app/workflows`, `app/agents`, `app/tools`, `app/jobs/workflows`) are all autoloaded by Zeitwerk without configuration.

**Tech Stack:** Rails 8.1, ruby_llm ~1.15 (RubyLLM::Tool, RubyLLM::Schema, Anthropic prompt caching), RSpec + FactoryBot, Active Job (Solid Queue)

---

## File Map

**New files:**
- `db/migrate/TIMESTAMP_create_monthly_updates.rb`
- `db/migrate/TIMESTAMP_create_mentor_suggestions.rb`
- `app/models/monthly_update.rb`
- `app/models/mentor_suggestion.rb`
- `app/controllers/mentor/base_controller.rb`
- `app/controllers/mentor/startups_controller.rb`
- `app/controllers/mentor/monthly_updates_controller.rb`
- `app/views/mentor/startups/index.html.erb`
- `app/views/mentor/startups/show.html.erb`
- `app/views/mentor/monthly_updates/index.html.erb`
- `app/views/mentor/monthly_updates/new.html.erb`
- `app/workflows/monthly_update_summarization_workflow.rb`
- `app/jobs/workflows/monthly_update_summarization_workflow_job.rb`
- `app/agents/summarization_agent.rb`
- `app/agents/matcher_agent.rb`
- `app/tools/suggest_mentor.rb`
- `spec/models/monthly_update_spec.rb`
- `spec/models/mentor_suggestion_spec.rb`
- `spec/requests/mentor/startups_spec.rb`
- `spec/requests/mentor/monthly_updates_spec.rb`
- `spec/factories/monthly_updates.rb`
- `spec/factories/mentor_suggestions.rb`
- `spec/tools/suggest_mentor_spec.rb`
- `spec/agents/summarization_agent_spec.rb`
- `spec/agents/matcher_agent_spec.rb`
- `spec/workflows/monthly_update_summarization_workflow_spec.rb`
- `spec/jobs/workflows/monthly_update_summarization_workflow_job_spec.rb`
- `spec/fixtures/files/transcript.txt`

**Modified files:**
- `config/routes.rb` — add `mentor` namespace
- `app/models/startup.rb` — add `has_many :monthly_updates`
- `app/models/user.rb` — add `has_many :mentored_startups`
- `spec/models/startup_spec.rb` — add monthly_updates association test

---

## Task 1: MonthlyUpdate migration and model

**Files:**
- Create: `db/migrate/TIMESTAMP_create_monthly_updates.rb`
- Create: `app/models/monthly_update.rb`
- Create: `spec/models/monthly_update_spec.rb`
- Create: `spec/factories/monthly_updates.rb`

- [ ] **Step 1: Write failing model spec**

```ruby
# spec/models/monthly_update_spec.rb
require 'rails_helper'

RSpec.describe MonthlyUpdate, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:startup) }
    it { is_expected.to have_many(:mentor_suggestions) }
  end

  describe "status enum" do
    it "defaults to created" do
      expect(MonthlyUpdate.new.status).to eq("created")
    end

    it "has all expected statuses" do
      expect(MonthlyUpdate.statuses.keys).to match_array(
        %w[created agent_processing_started agent_processing_completed agent_processing_failed]
      )
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/models/monthly_update_spec.rb`
Expected: FAIL with "uninitialized constant MonthlyUpdate"

- [ ] **Step 3: Generate migration**

```bash
bin/rails generate migration CreateMonthlyUpdates
```

Edit the generated file (timestamp will vary):

```ruby
class CreateMonthlyUpdates < ActiveRecord::Migration[8.1]
  def change
    create_table :monthly_updates do |t|
      t.references :startup, null: false, foreign_key: true
      t.string :status, null: false, default: "created"
      t.text :raw_transcript_text
      t.text :ai_raw_response
      t.text :ai_summary
      t.json :ai_risks
      t.json :ai_requests
      t.json :ai_hypothesys
      t.json :ai_next_steps

      t.timestamps
    end
  end
end
```

Run: `bin/rails db:migrate`

- [ ] **Step 4: Write model**

```ruby
# app/models/monthly_update.rb
class MonthlyUpdate < ApplicationRecord
  belongs_to :startup
  has_many :mentor_suggestions, dependent: :destroy

  enum :status, {
    created: "created",
    agent_processing_started: "agent_processing_started",
    agent_processing_completed: "agent_processing_completed",
    agent_processing_failed: "agent_processing_failed"
  }, default: :created
end
```

- [ ] **Step 5: Write factory**

```ruby
# spec/factories/monthly_updates.rb
FactoryBot.define do
  factory :monthly_update do
    association :startup
    status { "created" }
    raw_transcript_text { "This month we hit 100 MRR. We hypothesize pricing is wrong." }
  end
end
```

- [ ] **Step 6: Run tests and confirm pass**

Run: `bundle exec rspec spec/models/monthly_update_spec.rb`
Expected: All green

- [ ] **Step 7: Commit**

```bash
git add db/migrate/*_create_monthly_updates.rb app/models/monthly_update.rb spec/models/monthly_update_spec.rb spec/factories/monthly_updates.rb db/schema.rb
git commit -m "feat: add MonthlyUpdate model"
```

---

## Task 2: MentorSuggestion migration and model

**Files:**
- Create: `db/migrate/TIMESTAMP_create_mentor_suggestions.rb`
- Create: `app/models/mentor_suggestion.rb`
- Create: `spec/models/mentor_suggestion_spec.rb`
- Create: `spec/factories/mentor_suggestions.rb`

- [ ] **Step 1: Write failing model spec**

```ruby
# spec/models/mentor_suggestion_spec.rb
require 'rails_helper'

RSpec.describe MentorSuggestion, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:monthly_update) }
    it { is_expected.to belong_to(:mentor).class_name("User") }
  end

  describe "validations" do
    it "is valid with score 0" do
      expect(build(:mentor_suggestion, score: 0)).to be_valid
    end

    it "is valid with score 100" do
      expect(build(:mentor_suggestion, score: 100)).to be_valid
    end

    it "is invalid with score 101" do
      suggestion = build(:mentor_suggestion, score: 101)
      expect(suggestion).not_to be_valid
      expect(suggestion.errors[:score]).to be_present
    end

    it "is invalid with score -1" do
      suggestion = build(:mentor_suggestion, score: -1)
      expect(suggestion).not_to be_valid
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/models/mentor_suggestion_spec.rb`
Expected: FAIL with "uninitialized constant MentorSuggestion"

- [ ] **Step 3: Generate migration**

```bash
bin/rails generate migration CreateMentorSuggestions
```

Edit the generated file:

```ruby
class CreateMentorSuggestions < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_suggestions do |t|
      t.references :monthly_update, null: false, foreign_key: true
      t.references :mentor, null: false, foreign_key: { to_table: :users }
      t.text :hypotheses, null: false
      t.text :explanation, null: false
      t.integer :score, null: false

      t.timestamps
    end
  end
end
```

Run: `bin/rails db:migrate`

- [ ] **Step 4: Write model**

```ruby
# app/models/mentor_suggestion.rb
class MentorSuggestion < ApplicationRecord
  belongs_to :monthly_update
  belongs_to :mentor, class_name: "User"

  validates :score, numericality: { in: 0..100 }
end
```

- [ ] **Step 5: Write factory**

```ruby
# spec/factories/mentor_suggestions.rb
FactoryBot.define do
  factory :mentor_suggestion do
    association :monthly_update
    association :mentor, factory: [:user, :mentor]
    hypotheses { "Pricing model needs adjustment" }
    explanation { "This mentor has expertise in SaaS pricing" }
    score { 85 }
  end
end
```

- [ ] **Step 6: Run tests and confirm pass**

Run: `bundle exec rspec spec/models/mentor_suggestion_spec.rb`
Expected: All green

- [ ] **Step 7: Commit**

```bash
git add db/migrate/*_create_mentor_suggestions.rb app/models/mentor_suggestion.rb spec/models/mentor_suggestion_spec.rb spec/factories/mentor_suggestions.rb db/schema.rb
git commit -m "feat: add MentorSuggestion model"
```

---

## Task 3: Update Startup and User models

**Files:**
- Modify: `app/models/startup.rb`
- Modify: `app/models/user.rb`
- Modify: `spec/models/startup_spec.rb`

- [ ] **Step 1: Add failing test for Startup#monthly_updates**

In `spec/models/startup_spec.rb`, add a new describe block at the end:

```ruby
describe "monthly updates" do
  it { is_expected.to have_many(:monthly_updates) }
end
```

Run: `bundle exec rspec spec/models/startup_spec.rb`
Expected: FAIL on the new example

- [ ] **Step 2: Add has_many :monthly_updates to Startup**

In `app/models/startup.rb`, add after the `enum :tracking_status` line:

```ruby
has_many :monthly_updates, dependent: :destroy
```

- [ ] **Step 3: Add has_many :mentored_startups to User**

In `app/models/user.rb`, add after `has_many :startups`:

```ruby
has_many :mentored_startups, class_name: "Startup", foreign_key: :mentor_id, dependent: :nullify
```

Note: `mentored_startups` scopes to startups where the user is the *assigned mentor* (`mentor_id`), distinct from `startups` where the user is the founder (`user_id`). Mentor controllers use `mentored_startups` for authorization.

- [ ] **Step 4: Run tests and confirm pass**

Run: `bundle exec rspec spec/models/startup_spec.rb`
Expected: All green

- [ ] **Step 5: Commit**

```bash
git add app/models/startup.rb app/models/user.rb spec/models/startup_spec.rb
git commit -m "feat: add monthly_updates to Startup, mentored_startups to User"
```

---

## Task 4: Routes and Mentor::BaseController

**Files:**
- Modify: `config/routes.rb`
- Create: `app/controllers/mentor/base_controller.rb`

- [ ] **Step 1: Add mentor namespace routes**

In `config/routes.rb`, add inside `Rails.application.routes.draw do`:

```ruby
namespace :mentor do
  resources :startups, only: [:index, :show] do
    resources :monthly_updates, only: [:index, :new, :create]
  end
end
```

- [ ] **Step 2: Verify routes**

Run: `bin/rails routes | grep mentor`

Expected output includes these routes:
```
mentor_startups                        GET  /mentor/startups(.:format)
mentor_startup                         GET  /mentor/startups/:id(.:format)
mentor_startup_monthly_updates         GET  /mentor/startups/:startup_id/monthly_updates(.:format)
new_mentor_startup_monthly_update      GET  /mentor/startups/:startup_id/monthly_updates/new(.:format)
mentor_startup_monthly_updates         POST /mentor/startups/:startup_id/monthly_updates(.:format)
```

- [ ] **Step 3: Create Mentor::BaseController**

```ruby
# app/controllers/mentor/base_controller.rb
class Mentor::BaseController < ApplicationController
  before_action :require_mentor!

  private

  def require_mentor!
    redirect_to root_path unless Current.session.user.mentor?
  end
end
```

- [ ] **Step 4: Commit**

```bash
git add config/routes.rb app/controllers/mentor/base_controller.rb
git commit -m "feat: add mentor namespace routes and Mentor::BaseController"
```

---

## Task 5: Mentor::StartupsController + views + request spec

**Files:**
- Create: `app/controllers/mentor/startups_controller.rb`
- Create: `app/views/mentor/startups/index.html.erb`
- Create: `app/views/mentor/startups/show.html.erb`
- Create: `spec/requests/mentor/startups_spec.rb`

- [ ] **Step 1: Write failing request spec**

```ruby
# spec/requests/mentor/startups_spec.rb
require 'rails_helper'

RSpec.describe "Mentor::Startups", type: :request do
  let(:mentor) { create(:user, :mentor) }
  let(:founder) { create(:user) }
  let!(:startup) { create(:startup, user: founder, mentor: mentor) }

  describe "GET /mentor/startups" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get mentor_startups_path
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated as founder (not mentor)" do
      before { sign_in(founder) }

      it "redirects to root" do
        get mentor_startups_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 and lists mentored startups" do
        get mentor_startups_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(startup.name)
      end

      it "does not list startups not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startups_path
        expect(response.body).not_to include(other_startup.name)
      end
    end
  end

  describe "GET /mentor/startups/:id" do
    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 for a mentored startup" do
        get mentor_startup_path(startup)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(startup.name)
      end

      it "returns 404 for startup not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startup_path(other_startup)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/requests/mentor/startups_spec.rb`
Expected: FAIL (routing or uninitialized constant error)

- [ ] **Step 3: Write controller**

```ruby
# app/controllers/mentor/startups_controller.rb
class Mentor::StartupsController < Mentor::BaseController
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

- [ ] **Step 4: Write views**

```erb
<%# app/views/mentor/startups/index.html.erb %>
<h1>My Startups</h1>
<% @startups.each do |startup| %>
  <p><%= link_to startup.name, mentor_startup_path(startup) %></p>
<% end %>
```

```erb
<%# app/views/mentor/startups/show.html.erb %>
<h1><%= @startup.name %></h1>
<p><%= link_to "Monthly Updates", mentor_startup_monthly_updates_path(@startup) %></p>
```

- [ ] **Step 5: Run tests and confirm pass**

Run: `bundle exec rspec spec/requests/mentor/startups_spec.rb`
Expected: All green

- [ ] **Step 6: Commit**

```bash
git add app/controllers/mentor/startups_controller.rb app/views/mentor/startups/ spec/requests/mentor/startups_spec.rb
git commit -m "feat: add Mentor::StartupsController"
```

---

## Task 6: Mentor::MonthlyUpdatesController + views + request spec

**Files:**
- Create: `app/controllers/mentor/monthly_updates_controller.rb`
- Create: `app/views/mentor/monthly_updates/index.html.erb`
- Create: `app/views/mentor/monthly_updates/new.html.erb`
- Create: `spec/requests/mentor/monthly_updates_spec.rb`
- Create: `spec/fixtures/files/transcript.txt`

- [ ] **Step 1: Create fixture file**

Create `spec/fixtures/files/transcript.txt` with any text content:

```
Monthly update: We hit 100k MRR this month.
Risks: Churn is rising.
Hypothesis: Our pricing model needs adjustment.
Next steps: Review pricing tiers.
```

- [ ] **Step 2: Write failing request spec**

```ruby
# spec/requests/mentor/monthly_updates_spec.rb
require 'rails_helper'

RSpec.describe "Mentor::MonthlyUpdates", type: :request do
  let(:mentor) { create(:user, :mentor) }
  let(:founder) { create(:user) }
  let!(:startup) { create(:startup, user: founder, mentor: mentor) }
  let!(:monthly_update) { create(:monthly_update, startup: startup) }

  describe "GET /mentor/startups/:startup_id/monthly_updates" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get mentor_startup_monthly_updates_path(startup)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 and includes monthly update status" do
        get mentor_startup_monthly_updates_path(startup)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(monthly_update.status)
      end

      it "returns 404 for startup not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startup_monthly_updates_path(other_startup)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /mentor/startups/:startup_id/monthly_updates/new" do
    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200" do
        get new_mentor_startup_monthly_update_path(startup)
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "POST /mentor/startups/:startup_id/monthly_updates" do
    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      let(:txt_file) { fixture_file_upload("transcript.txt", "text/plain") }

      it "creates a monthly update and enqueues the workflow job" do
        expect {
          post mentor_startup_monthly_updates_path(startup),
               params: { transcript_file: txt_file }
        }.to have_enqueued_job(Workflows::MonthlyUpdateSummarizationWorkflowJob)

        new_update = startup.monthly_updates.last
        expect(new_update.raw_transcript_text).to be_present
        expect(response).to redirect_to(mentor_startup_monthly_updates_path(startup))
      end

      it "returns unprocessable_entity when no file is provided" do
        post mentor_startup_monthly_updates_path(startup), params: {}
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns unprocessable_entity for file over 5MB" do
        large_content = "x" * (5.megabytes + 1)
        large_file = Rack::Test::UploadedFile.new(
          StringIO.new(large_content), "text/plain", original_filename: "large.txt"
        )
        post mentor_startup_monthly_updates_path(startup),
             params: { transcript_file: large_file }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
```

- [ ] **Step 3: Run test to confirm it fails**

Run: `bundle exec rspec spec/requests/mentor/monthly_updates_spec.rb`
Expected: FAIL

- [ ] **Step 4: Write controller**

```ruby
# app/controllers/mentor/monthly_updates_controller.rb
class Mentor::MonthlyUpdatesController < Mentor::BaseController
  before_action :set_startup

  def index
    @monthly_updates = @startup.monthly_updates.order(created_at: :desc)
  end

  def new
    @monthly_update = MonthlyUpdate.new
  end

  def create
    file = params[:transcript_file]

    if file.nil?
      @monthly_update = MonthlyUpdate.new
      return render :new, status: :unprocessable_entity
    end

    if file.size > 5.megabytes
      @monthly_update = MonthlyUpdate.new
      return render :new, status: :unprocessable_entity
    end

    @monthly_update = @startup.monthly_updates.create!(raw_transcript_text: file.read)
    Workflows::MonthlyUpdateSummarizationWorkflowJob.perform_later(@monthly_update.id)
    redirect_to mentor_startup_monthly_updates_path(@startup)
  end

  private

  def set_startup
    @startup = Current.session.user.mentored_startups.find(params[:startup_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
```

- [ ] **Step 5: Write views**

```erb
<%# app/views/mentor/monthly_updates/index.html.erb %>
<h1>Monthly Updates — <%= @startup.name %></h1>
<p><%= link_to "Add Update", new_mentor_startup_monthly_update_path(@startup) %></p>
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

```erb
<%# app/views/mentor/monthly_updates/new.html.erb %>
<h1>New Monthly Update — <%= @startup.name %></h1>
<%= form_with url: mentor_startup_monthly_updates_path(@startup), multipart: true do |f| %>
  <p>
    <%= label_tag :transcript_file, "Upload transcript (.txt, max 5MB)" %>
    <%= file_field_tag :transcript_file, accept: ".txt" %>
  </p>
  <%= f.submit "Upload" %>
<% end %>
```

- [ ] **Step 6: Run tests and confirm pass**

Run: `bundle exec rspec spec/requests/mentor/monthly_updates_spec.rb`
Expected: All green

- [ ] **Step 7: Commit**

```bash
git add app/controllers/mentor/monthly_updates_controller.rb \
        app/views/mentor/monthly_updates/ \
        spec/requests/mentor/monthly_updates_spec.rb \
        spec/fixtures/files/transcript.txt
git commit -m "feat: add Mentor::MonthlyUpdatesController"
```

---

## Task 7: SuggestMentor tool

**Files:**
- Create: `app/tools/suggest_mentor.rb`
- Create: `spec/tools/suggest_mentor_spec.rb`

- [ ] **Step 1: Write failing spec**

```ruby
# spec/tools/suggest_mentor_spec.rb
require 'rails_helper'

RSpec.describe SuggestMentor do
  let(:mentor) { create(:user, :mentor) }
  let(:monthly_update) { create(:monthly_update) }
  let(:tool) { described_class.new(monthly_update: monthly_update) }

  describe "#execute" do
    it "creates a MentorSuggestion with all fields" do
      expect {
        tool.execute(
          mentor_id: mentor.id,
          hypothesis: "Our pricing model needs to change",
          explanation: "This mentor has SaaS pricing expertise",
          score: 85
        )
      }.to change(MentorSuggestion, :count).by(1)

      suggestion = MentorSuggestion.last
      expect(suggestion.mentor).to eq(mentor)
      expect(suggestion.monthly_update).to eq(monthly_update)
      expect(suggestion.hypotheses).to eq("Our pricing model needs to change")
      expect(suggestion.explanation).to eq("This mentor has SaaS pricing expertise")
      expect(suggestion.score).to eq(85)
    end

    it "raises ActiveRecord::RecordNotFound for an unknown mentor_id" do
      expect {
        tool.execute(mentor_id: 0, hypothesis: "h", explanation: "e", score: 50)
      }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it "only matches users with the mentor role" do
      founder = create(:user)
      expect {
        tool.execute(mentor_id: founder.id, hypothesis: "h", explanation: "e", score: 50)
      }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/tools/suggest_mentor_spec.rb`
Expected: FAIL with "uninitialized constant SuggestMentor"

- [ ] **Step 3: Write tool**

```ruby
# app/tools/suggest_mentor.rb
class SuggestMentor < RubyLLM::Tool
  description "Suggest a mentor for a startup hypothesis based on expertise match"

  param :mentor_id, type: :integer, desc: "The mentor's user ID"
  param :hypothesis, type: :string, desc: "The startup hypothesis being addressed"
  param :explanation, type: :string, desc: "Why this mentor matches the hypothesis"
  param :score, type: :integer, desc: "Match score from 0 (no match) to 100 (perfect match)"

  def initialize(monthly_update:)
    @monthly_update = monthly_update
  end

  def execute(mentor_id:, hypothesis:, explanation:, score:)
    mentor = User.mentors.find(mentor_id)
    @monthly_update.mentor_suggestions.create!(
      mentor: mentor,
      hypotheses: hypothesis,
      explanation: explanation,
      score: score
    )
    "Suggested #{mentor.first_name} #{mentor.last_name} with score #{score}"
  end
end
```

- [ ] **Step 4: Run tests and confirm pass**

Run: `bundle exec rspec spec/tools/suggest_mentor_spec.rb`
Expected: All green

- [ ] **Step 5: Commit**

```bash
git add app/tools/suggest_mentor.rb spec/tools/suggest_mentor_spec.rb
git commit -m "feat: add SuggestMentor tool"
```

---

## Task 8: SummarizationAgent

**Files:**
- Create: `app/agents/summarization_agent.rb`
- Create: `spec/agents/summarization_agent_spec.rb`

- [ ] **Step 1: Write failing spec**

```ruby
# spec/agents/summarization_agent_spec.rb
require 'rails_helper'

RSpec.describe SummarizationAgent do
  let(:transcript) { "We hit 100k MRR. Our pricing hypothesis may be wrong. Key risk: churn." }
  let(:agent) { described_class.new(transcript: transcript) }

  describe "#run" do
    let(:parsed_content) do
      {
        "summary" => "Startup reached 100k MRR with pricing concerns",
        "risks" => ["Churn"],
        "requests" => [],
        "hypothesys" => ["Pricing model needs adjustment"],
        "next_steps" => ["Review pricing tier"]
      }
    end

    let(:mock_response) { instance_double(RubyLLM::Message, content: parsed_content) }
    let(:mock_chat) { instance_double(RubyLLM::Chat) }

    before do
      allow(RubyLLM).to receive(:chat).and_return(mock_chat)
      allow(mock_chat).to receive(:with_schema).and_return(mock_chat)
      allow(mock_chat).to receive(:ask).and_return(mock_response)
    end

    it "returns a hash with all expected keys" do
      result = agent.run
      expect(result.keys).to match_array([:raw_response, :summary, :risks, :requests, :hypothesys, :next_steps])
    end

    it "returns the parsed content fields as symbols" do
      result = agent.run
      expect(result[:summary]).to eq("Startup reached 100k MRR with pricing concerns")
      expect(result[:risks]).to eq(["Churn"])
      expect(result[:hypothesys]).to eq(["Pricing model needs adjustment"])
    end

    it "passes the SCHEMA constant to with_schema" do
      agent.run
      expect(mock_chat).to have_received(:with_schema).with(SummarizationAgent::SCHEMA)
    end

    it "includes the transcript in the ask prompt" do
      agent.run
      expect(mock_chat).to have_received(:ask).with(a_string_including(transcript))
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/agents/summarization_agent_spec.rb`
Expected: FAIL with "uninitialized constant SummarizationAgent"

- [ ] **Step 3: Write agent**

```ruby
# app/agents/summarization_agent.rb
class SummarizationAgent
  SCHEMA = {
    type: "object",
    properties: {
      summary: { type: "string", description: "Overall summary of the monthly update" },
      risks: { type: "array", items: { type: "string" }, description: "Identified risks" },
      requests: { type: "array", items: { type: "string" }, description: "Requests from the startup" },
      hypothesys: { type: "array", items: { type: "string" }, description: "Hypotheses identified in the update" },
      next_steps: { type: "array", items: { type: "string" }, description: "Recommended next steps" }
    },
    required: %w[summary risks requests hypothesys next_steps],
    additionalProperties: false
  }.freeze

  def initialize(transcript:)
    @transcript = transcript
  end

  def run
    chat = RubyLLM.chat
    response = chat.with_schema(SCHEMA).ask(prompt)
    content = response.content
    {
      raw_response: content.to_json,
      summary: content["summary"],
      risks: content["risks"],
      requests: content["requests"],
      hypothesys: content["hypothesys"],
      next_steps: content["next_steps"]
    }
  end

  private

  def prompt
    <<~PROMPT
      Analyze the following monthly startup update transcript and extract structured information.

      Transcript:
      #{@transcript}
    PROMPT
  end
end
```

- [ ] **Step 4: Run tests and confirm pass**

Run: `bundle exec rspec spec/agents/summarization_agent_spec.rb`
Expected: All green

- [ ] **Step 5: Commit**

```bash
git add app/agents/summarization_agent.rb spec/agents/summarization_agent_spec.rb
git commit -m "feat: add SummarizationAgent"
```

---

## Task 9: MatcherAgent

**Files:**
- Create: `app/agents/matcher_agent.rb`
- Create: `spec/agents/matcher_agent_spec.rb`

- [ ] **Step 1: Write failing spec**

```ruby
# spec/agents/matcher_agent_spec.rb
require 'rails_helper'

RSpec.describe MatcherAgent do
  let!(:mentor) { create(:user, :mentor, first_name: "Alice", last_name: "Smith") }
  let!(:mentor_card) { create(:mentor_card, mentor: mentor, expertise: "SaaS pricing") }
  let(:monthly_update) { create(:monthly_update) }
  let(:agent) { described_class.new(hypothesis: "Our pricing model is wrong", monthly_update: monthly_update) }

  describe "#run" do
    let(:mock_chat) { instance_double(RubyLLM::Chat) }
    let(:mock_response) { instance_double(RubyLLM::Message, content: "Done") }

    before do
      allow(RubyLLM).to receive(:chat).and_return(mock_chat)
      allow(mock_chat).to receive(:add_message).and_return(mock_chat)
      allow(mock_chat).to receive(:with_tool).and_return(mock_chat)
      allow(mock_chat).to receive(:ask).and_return(mock_response)
    end

    it "adds a system message" do
      agent.run
      expect(mock_chat).to have_received(:add_message).with(hash_including(role: :system))
    end

    it "attaches a SuggestMentor tool instance" do
      agent.run
      expect(mock_chat).to have_received(:with_tool).with(an_instance_of(SuggestMentor))
    end

    it "includes the hypothesis in the ask prompt" do
      agent.run
      expect(mock_chat).to have_received(:ask).with(a_string_including("Our pricing model is wrong"))
    end

    it "includes mentor info in the system message" do
      agent.run
      expect(mock_chat).to have_received(:add_message).with(
        hash_including(content: satisfy { |c| c.to_s.include?("Alice") })
      )
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/agents/matcher_agent_spec.rb`
Expected: FAIL with "uninitialized constant MatcherAgent"

- [ ] **Step 3: Write agent**

```ruby
# app/agents/matcher_agent.rb
class MatcherAgent
  def initialize(hypothesis:, monthly_update:)
    @hypothesis = hypothesis
    @monthly_update = monthly_update
  end

  def run
    mentors = User.mentors.includes(:mentor_card)
    mentor_list = format_mentor_list(mentors)

    system_content = RubyLLM::Providers::Anthropic::Content.new(
      "You are a mentor matching assistant for a startup accelerator.\n\n" \
      "Available mentors:\n#{mentor_list}",
      cache: true
    )

    chat = RubyLLM.chat
    chat.add_message(role: :system, content: system_content)
    chat.with_tool(SuggestMentor.new(monthly_update: @monthly_update))
    chat.ask(<<~PROMPT)
      Find the best matching mentors for this startup hypothesis.
      Call the suggest_mentor tool up to 5 times, once for each of the best-matching mentors.

      Hypothesis: #{@hypothesis}
    PROMPT
  end

  private

  def format_mentor_list(mentors)
    mentors.map do |mentor|
      card = mentor.mentor_card
      parts = ["ID: #{mentor.id}", "Name: #{mentor.first_name} #{mentor.last_name}"]
      parts << "Position: #{card.current_position}" if card&.current_position.present?
      parts << "Expertise: #{card.expertise}" if card&.expertise.present?
      parts.join(" | ")
    end.join("\n")
  end
end
```

- [ ] **Step 4: Run tests and confirm pass**

Run: `bundle exec rspec spec/agents/matcher_agent_spec.rb`
Expected: All green

- [ ] **Step 5: Commit**

```bash
git add app/agents/matcher_agent.rb spec/agents/matcher_agent_spec.rb
git commit -m "feat: add MatcherAgent"
```

---

## Task 10: MonthlyUpdateSummarizationWorkflow

**Files:**
- Create: `app/workflows/monthly_update_summarization_workflow.rb`
- Create: `spec/workflows/monthly_update_summarization_workflow_spec.rb`

- [ ] **Step 1: Write failing spec**

```ruby
# spec/workflows/monthly_update_summarization_workflow_spec.rb
require 'rails_helper'

RSpec.describe MonthlyUpdateSummarizationWorkflow do
  let(:monthly_update) { create(:monthly_update) }
  let(:workflow) { described_class.new(monthly_update: monthly_update) }

  let(:summarization_result) do
    {
      raw_response: '{"summary":"good"}',
      summary: "Monthly summary",
      risks: ["market risk"],
      requests: ["need intro"],
      hypothesys: ["pricing hypothesis", "growth hypothesis"],
      next_steps: ["review pricing"]
    }
  end

  let(:mock_summarization_agent) { instance_double(SummarizationAgent, run: summarization_result) }
  let(:mock_matcher_agent) { instance_double(MatcherAgent, run: nil) }

  before do
    allow(SummarizationAgent).to receive(:new).and_return(mock_summarization_agent)
    allow(MatcherAgent).to receive(:new).and_return(mock_matcher_agent)
  end

  describe "#run" do
    it "sets status to agent_processing_completed on success" do
      workflow.run
      expect(monthly_update.reload.status).to eq("agent_processing_completed")
    end

    it "saves all ai fields on the monthly update" do
      workflow.run
      update = monthly_update.reload
      expect(update.ai_raw_response).to eq('{"summary":"good"}')
      expect(update.ai_summary).to eq("Monthly summary")
      expect(update.ai_risks).to eq(["market risk"])
      expect(update.ai_requests).to eq(["need intro"])
      expect(update.ai_hypothesys).to eq(["pricing hypothesis", "growth hypothesis"])
      expect(update.ai_next_steps).to eq(["review pricing"])
    end

    it "passes the transcript to SummarizationAgent" do
      workflow.run
      expect(SummarizationAgent).to have_received(:new).with(
        transcript: monthly_update.raw_transcript_text
      )
    end

    it "runs MatcherAgent for each hypothesis" do
      workflow.run
      expect(MatcherAgent).to have_received(:new).with(
        hypothesis: "pricing hypothesis",
        monthly_update: monthly_update
      )
      expect(MatcherAgent).to have_received(:new).with(
        hypothesis: "growth hypothesis",
        monthly_update: monthly_update
      )
    end

    it "sets status to agent_processing_failed on exception and re-raises" do
      allow(SummarizationAgent).to receive(:new).and_raise(StandardError, "LLM error")
      expect { workflow.run }.to raise_error(StandardError, "LLM error")
      expect(monthly_update.reload.status).to eq("agent_processing_failed")
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/workflows/monthly_update_summarization_workflow_spec.rb`
Expected: FAIL with "uninitialized constant MonthlyUpdateSummarizationWorkflow"

- [ ] **Step 3: Write workflow**

```ruby
# app/workflows/monthly_update_summarization_workflow.rb
class MonthlyUpdateSummarizationWorkflow
  def initialize(monthly_update:)
    @monthly_update = monthly_update
  end

  def run
    @monthly_update.update!(status: :agent_processing_started)

    result = SummarizationAgent.new(transcript: @monthly_update.raw_transcript_text).run

    @monthly_update.update!(
      ai_raw_response: result[:raw_response],
      ai_summary: result[:summary],
      ai_risks: result[:risks],
      ai_requests: result[:requests],
      ai_hypothesys: result[:hypothesys],
      ai_next_steps: result[:next_steps]
    )

    Array(@monthly_update.ai_hypothesys).each do |hypothesis|
      MatcherAgent.new(hypothesis: hypothesis, monthly_update: @monthly_update).run
    end

    @monthly_update.update!(status: :agent_processing_completed)
  rescue => e
    @monthly_update.update!(status: :agent_processing_failed)
    raise
  end
end
```

- [ ] **Step 4: Run tests and confirm pass**

Run: `bundle exec rspec spec/workflows/monthly_update_summarization_workflow_spec.rb`
Expected: All green

- [ ] **Step 5: Commit**

```bash
git add app/workflows/monthly_update_summarization_workflow.rb spec/workflows/monthly_update_summarization_workflow_spec.rb
git commit -m "feat: add MonthlyUpdateSummarizationWorkflow"
```

---

## Task 11: Workflows::MonthlyUpdateSummarizationWorkflowJob

**Files:**
- Create: `app/jobs/workflows/monthly_update_summarization_workflow_job.rb`
- Create: `spec/jobs/workflows/monthly_update_summarization_workflow_job_spec.rb`

Note: Zeitwerk infers `Workflows::MonthlyUpdateSummarizationWorkflowJob` from `app/jobs/workflows/monthly_update_summarization_workflow_job.rb`. The controller already references this namespaced class name.

- [ ] **Step 1: Write failing spec**

```ruby
# spec/jobs/workflows/monthly_update_summarization_workflow_job_spec.rb
require 'rails_helper'

RSpec.describe Workflows::MonthlyUpdateSummarizationWorkflowJob, type: :job do
  let(:monthly_update) { create(:monthly_update) }

  describe "#perform" do
    let(:mock_workflow) { instance_double(MonthlyUpdateSummarizationWorkflow, run: nil) }

    before do
      allow(MonthlyUpdateSummarizationWorkflow).to receive(:new).and_return(mock_workflow)
    end

    it "instantiates the workflow with the monthly_update and calls run" do
      described_class.new.perform(monthly_update.id)
      expect(MonthlyUpdateSummarizationWorkflow).to have_received(:new).with(
        monthly_update: monthly_update
      )
      expect(mock_workflow).to have_received(:run)
    end
  end
end
```

- [ ] **Step 2: Run test to confirm it fails**

Run: `bundle exec rspec spec/jobs/workflows/monthly_update_summarization_workflow_job_spec.rb`
Expected: FAIL with "uninitialized constant Workflows"

- [ ] **Step 3: Write job**

```ruby
# app/jobs/workflows/monthly_update_summarization_workflow_job.rb
module Workflows
  class MonthlyUpdateSummarizationWorkflowJob < ApplicationJob
    def perform(monthly_update_id)
      MonthlyUpdateSummarizationWorkflow.new(
        monthly_update: MonthlyUpdate.find(monthly_update_id)
      ).run
    end
  end
end
```

- [-] **Step 4: Run full test suite**

Run: `bundle exec rspec`
Expected: All green, no regressions

- [-] **Step 5: Commit**

```bash
git add app/jobs/workflows/monthly_update_summarization_workflow_job.rb \
        spec/jobs/workflows/monthly_update_summarization_workflow_job_spec.rb
git commit -m "feat: add Workflows::MonthlyUpdateSummarizationWorkflowJob"
```


## Task 12: Save agents chats to Ai:Chat model

- [ ] **Step 1: Add factories for Ai::* models** 


## Task 13: Improve spec for MonthlyUpdateSummarizationWorkflow

It should mock raw http requests and check saving chat data in db

- [ ] Improve workflow spec

- [ ] Remove agents specific specs (it tests library in general)

