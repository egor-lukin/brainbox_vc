require 'rails_helper'

RSpec.describe MentorCard, type: :model do
  describe "associations" do
    it "belongs to a mentor User" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor)
      expect(card.mentor).to eq(mentor)
    end

    it "is accessible from the User as mentor_card" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor)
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

  describe "store_accessor on :info" do
    it "reads and writes full_name through the info jsonb column" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, full_name: "Ivan Petrov")
      card.reload
      expect(card.full_name).to eq("Ivan Petrov")
    end

    it "reads and writes preferred_stages array through info" do
      mentor = create(:user, :independent_mentor)
      card = create(:mentor_card, mentor: mentor, preferred_stages: [ "seed", "Series A" ])
      card.reload
      expect(card.preferred_stages).to eq([ "seed", "Series A" ])
    end
  end

  describe "#completed?" do
    let(:mentor) { create(:user, :independent_mentor) }

    it "returns false when info fields are blank" do
      card = create(:mentor_card, mentor: mentor)
      expect(card.completed?).to be false
    end

    it "returns true when all required fields are filled" do
      card = create(:mentor_card, :completed, mentor: mentor)
      expect(card.completed?).to be true
    end

    it "returns false when a scalar field is missing" do
      card = create(:mentor_card, :completed, mentor: mentor, superpower: nil)
      expect(card.completed?).to be false
    end

    it "returns false when an array field is empty" do
      card = create(:mentor_card, :completed, mentor: mentor, preferred_stages: [])
      expect(card.completed?).to be false
    end
  end

  describe "status" do
    let(:mentor) { create(:user, :independent_mentor) }

    it "defaults to pending" do
      card = create(:mentor_card, mentor: mentor)
      expect(card.status).to eq("pending")
    end

    it "becomes completed when all required fields are present on save" do
      card = create(:mentor_card, :completed, mentor: mentor)
      expect(card.status).to eq("completed")
    end

    it "stays pending when a required field is missing" do
      card = create(:mentor_card, :completed, mentor: mentor)
      card.update!(superpower: nil)
      expect(card.reload.status).to eq("pending")
    end
  end
end
