require 'rails_helper'

RSpec.describe Startup, type: :model do
  describe "mentor associations" do
    let(:mentor) { create(:user, :independent_mentor) }
    let(:startup) { create(:startup) }

    it "can have a mentor assigned" do
      startup.update!(mentor: mentor)
      expect(startup.reload.mentor).to eq(mentor)
    end

    it "can have a mentor_matcher assigned" do
      startup.update!(mentor_matcher: mentor)
      expect(startup.reload.mentor_matcher).to eq(mentor)
    end

    it "does not require a mentor" do
      expect(startup.mentor).to be_nil
    end

    it "does not require a mentor_matcher" do
      expect(startup.mentor_matcher).to be_nil
    end
  end

  describe "monthly updates" do
    it "has many monthly updates" do
      assoc = Startup.reflect_on_association(:monthly_updates)
      expect(assoc).not_to be_nil
      expect(assoc.macro).to eq(:has_many)
    end
  end
end
