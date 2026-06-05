require 'rails_helper'

RSpec.describe MentorCard, type: :model do
  describe "associations" do
    it "belongs to a mentor User" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, participation_format: :time_on_equity)
      expect(card.mentor).to eq(mentor)
    end

    it "is accessible from the User as mentor_card" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, participation_format: :time_on_equity)
      expect(mentor.mentor_card).to eq(card)
    end

    it "enforces one card per mentor" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      duplicate = build(:mentor_card, mentor: mentor)
      expect(duplicate).not_to be_valid
    end
  end

  describe "enums" do
    it "accepts all participation_format values" do
      expect(MentorCard.participation_formats.keys).to match_array(
        %w[time_on_equity resources_on_equity time_and_money unknown]
      )
    end
  end
end
