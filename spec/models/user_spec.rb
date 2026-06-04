require 'rails_helper'

RSpec.describe User, type: :model do
  describe "enums" do
    it "includes mentor as a valid role" do
      expect(User.roles).to include("mentor")
    end

    it "includes not_participated as default mentor_matcher_status" do
      user = build(:user, :mentor)
      expect(user.mentor_matcher_status).to eq("not_participated")
    end

    it "accepts active and inactive mentor_matcher_status" do
      user = build(:user, :mentor, mentor_matcher_status: :active)
      expect(user.mentor_matcher_status).to eq("active")
    end

    it "accepts inactive mentor_matcher_status" do
      user = build(:user, :mentor, mentor_matcher_status: :inactive)
      expect(user.mentor_matcher_status).to eq("inactive")
    end
  end
end
