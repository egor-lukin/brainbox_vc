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
        hash_including(content: a_string_including("Alice"))
      )
    end

    it "includes mentor ID in the system message for tool calling" do
      agent.run
      expect(mock_chat).to have_received(:add_message).with(
        hash_including(content: a_string_including("ID: #{mentor.id}"))
      )
    end
  end
end
