require 'rails_helper'

RSpec.describe MonthlyUpdate, type: :model do
  describe "associations" do
    it "belongs to startup" do
      association = MonthlyUpdate.reflect_on_association(:startup)
      expect(association.macro).to eq(:belongs_to)
    end

    it "has many mentor_suggestions" do
      association = MonthlyUpdate.reflect_on_association(:mentor_suggestions)
      expect(association.macro).to eq(:has_many)
    end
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
