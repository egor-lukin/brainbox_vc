require 'rails_helper'

RSpec.describe MentorSuggestion, type: :model do
  describe "associations" do
    it "belongs to monthly_update" do
      association = MentorSuggestion.reflect_on_association(:monthly_update)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to mentor (User)" do
      association = MentorSuggestion.reflect_on_association(:mentor)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq("User")
    end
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
