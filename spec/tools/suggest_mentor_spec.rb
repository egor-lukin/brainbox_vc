require 'rails_helper'

RSpec.describe SuggestMentorTool do
  let(:mentor) { create(:user, :independent_mentor) }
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
