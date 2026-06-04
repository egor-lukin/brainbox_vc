require 'rails_helper'

RSpec.describe MonthlyUpdateSummarizationWorkflow do
  let(:monthly_update) { create(:monthly_update) }
  let(:workflow) { described_class.new(monthly_update: monthly_update) }

  let(:summarization_result) do
    {
      summary: "Monthly summary",
      risks: [ "market risk" ],
      requests: [ "need intro" ],
      hypothesys: [ "pricing hypothesis", "growth hypothesis" ],
      next_steps: [ "review pricing" ]
    }
  end

  describe "#run" do
    let!(:mentor_card1) { create(:mentor_card) }
    let!(:mentor_card2) { create(:mentor_card) }

    before do
      allow(SummarizationAgent).to receive(:new).and_call_original
      allow(MatcherAgent).to receive(:new).and_call_original

      summarization_response = {
        choices: [ { message: { content: summarization_result.to_json } } ]
      }

      tool_call_response1 = {
        choices: [ {
          message: {
            content: nil,
            tool_calls: [ {
              id: "call_001",
              type: "function",
              function: {
                name: "suggest_mentor",
                arguments: {
                  mentor_id: mentor_card1.mentor.id,
                  hypothesis: "pricing hypothesis",
                  explanation: "Expertise in SaaS pricing",
                  score: 85
                }.to_json
              }
            } ]
          }
        } ]
      }

      final_response1 = {
        choices: [ { message: { content: "Suggested a mentor for the pricing hypothesis." } } ]
      }

      tool_call_response2 = {
        choices: [ {
          message: {
            content: nil,
            tool_calls: [ {
              id: "call_002",
              type: "function",
              function: {
                name: "suggest_mentor",
                arguments: {
                  mentor_id: mentor_card2.mentor.id,
                  hypothesis: "growth hypothesis",
                  explanation: "Expertise in growth strategy",
                  score: 78
                }.to_json
              }
            } ]
          }
        } ]
      }

      final_response2 = {
        choices: [ { message: { content: "Suggested a mentor for the growth hypothesis." } } ]
      }

      stub_request(:post, "https://openrouter.ai/api/v1/chat/completions")
        .with(headers: { 'Content-Type' => 'application/json' })
        .to_return(
          { status: 200, body: summarization_response.to_json, headers: { 'Content-Type' => 'application/json' } },
          { status: 200, body: tool_call_response1.to_json, headers: { 'Content-Type' => 'application/json' } },
          { status: 200, body: final_response1.to_json, headers: { 'Content-Type' => 'application/json' } },
          { status: 200, body: tool_call_response2.to_json, headers: { 'Content-Type' => 'application/json' } },
          { status: 200, body: final_response2.to_json, headers: { 'Content-Type' => 'application/json' } }
        )
    end

    it "sets status to agent_processing_completed on success" do
      workflow.run
      expect(monthly_update.reload.status).to eq("agent_processing_completed")
    end

    it "saves all ai fields on the monthly update" do
      workflow.run
      update = monthly_update.reload
      expect(update.ai_raw_response).to eq(summarization_result.to_json)
      expect(update.ai_summary).to eq("Monthly summary")
      expect(update.ai_risks).to eq([ "market risk" ])
      expect(update.ai_requests).to eq([ "need intro" ])
      expect(update.ai_hypothesys).to eq([ "pricing hypothesis", "growth hypothesis" ])
      expect(update.ai_next_steps).to eq([ "review pricing" ])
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

    it "creates a MentorSuggestion for each hypothesis" do
      expect { workflow.run }.to change(MentorSuggestion, :count).by(2)
      suggestions = MentorSuggestion.all.to_a
      expect(suggestions.map(&:mentor)).to contain_exactly(mentor_card1.mentor, mentor_card2.mentor)
      expect(suggestions.map(&:monthly_update).uniq).to eq([ monthly_update ])
    end

    it "sets status to agent_processing_failed on exception and re-raises" do
      allow(SummarizationAgent).to receive(:new).and_raise(StandardError, "LLM error")
      expect { workflow.run }.to raise_error(StandardError, "LLM error")
      expect(monthly_update.reload.status).to eq("agent_processing_failed")
    end
  end
end
