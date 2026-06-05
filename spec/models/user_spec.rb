require 'rails_helper'

RSpec.describe User, type: :model do
  describe "enums" do
    it "includes independent_mentor as a valid role" do
      expect(User.roles).to include("independent_mentor")
    end

    it "includes partner_mentor as a valid role" do
      expect(User.roles).to include("partner_mentor")
    end

    it "does not include mentor as a valid role" do
      expect(User.roles).not_to include("mentor")
    end

    it "includes not_participated as default mentor_matcher_status" do
      user = build(:user, :independent_mentor)
      expect(user.mentor_matcher_status).to eq("not_participated")
    end

    it "accepts active mentor_matcher_status" do
      user = build(:user, :independent_mentor, mentor_matcher_status: :active)
      expect(user.mentor_matcher_status).to eq("active")
    end

    it "accepts inactive mentor_matcher_status" do
      user = build(:user, :independent_mentor, mentor_matcher_status: :inactive)
      expect(user.mentor_matcher_status).to eq("inactive")
    end
  end

  describe "validations" do
    it "requires first_name and last_name for independent_mentor" do
      user = build(:user, :independent_mentor, first_name: nil, last_name: nil)
      expect(user).not_to be_valid
    end

    it "requires first_name and last_name for partner_mentor" do
      user = build(:user, :partner_mentor, first_name: nil, last_name: nil)
      expect(user).not_to be_valid
    end

    it "does not require first_name and last_name for founder" do
      user = build(:user, first_name: nil, last_name: nil)
      expect(user).to be_valid
    end
  end

  describe "roles" do
    it "allows admin role" do
      user = build(:user, :admin)
      expect(user.admin?).to be true
    end
  end
end
