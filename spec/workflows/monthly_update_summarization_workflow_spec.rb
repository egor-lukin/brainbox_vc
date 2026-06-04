require 'rails_helper'

RSpec.describe MonthlyUpdateSummarizationWorkflow do
  let(:monthly_update) { create(:monthly_update) }
  let(:workflow) { described_class.new(monthly_update: monthly_update) }

  let(:summarization_result) do
    {
      raw_response: '{"summary":"good"}',
      summary: "Monthly summary",
      risks: [ "market risk" ],
      requests: [ "need intro" ],
      hypothesys: [ "pricing hypothesis", "growth hypothesis" ],
      next_steps: [ "review pricing" ]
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

    it "sets status to agent_processing_failed on exception and re-raises" do
      allow(SummarizationAgent).to receive(:new).and_raise(StandardError, "LLM error")
      expect { workflow.run }.to raise_error(StandardError, "LLM error")
      expect(monthly_update.reload.status).to eq("agent_processing_failed")
    end
  end
end
