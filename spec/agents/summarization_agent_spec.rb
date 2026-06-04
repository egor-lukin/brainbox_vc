# spec/agents/summarization_agent_spec.rb
require 'rails_helper'

RSpec.describe SummarizationAgent do
  let(:transcript) { "We hit 100k MRR. Our pricing hypothesis may be wrong. Key risk: churn." }
  let(:agent) { described_class.new(transcript: transcript) }

  describe "#run" do
    let(:parsed_content) do
      {
        "summary" => "Startup reached 100k MRR with pricing concerns",
        "risks" => [ "Churn" ],
        "requests" => [],
        "hypothesys" => [ "Pricing model needs adjustment" ],
        "next_steps" => [ "Review pricing tier" ]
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
      expect(result.keys).to match_array([ :raw_response, :summary, :risks, :requests, :hypothesys, :next_steps ])
    end

    it "returns the parsed content fields as symbols" do
      result = agent.run
      expect(result[:summary]).to eq("Startup reached 100k MRR with pricing concerns")
      expect(result[:risks]).to eq([ "Churn" ])
      expect(result[:hypothesys]).to eq([ "Pricing model needs adjustment" ])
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
