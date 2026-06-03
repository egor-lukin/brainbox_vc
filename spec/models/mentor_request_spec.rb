require 'rails_helper'

RSpec.describe MentorRequest, type: :model do
  describe "defaults" do
    it "sets status to not_approved" do
      request = MentorRequest.new
      expect(request.status).to eq("not_approved")
    end
  end

  describe "enums" do
    it "accepts all participation_format values" do
      expect(MentorRequest.participation_formats.keys).to match_array(
        %w[time_on_equity resources_on_equity time_and_money unknown]
      )
    end

    it "accepts not_approved and approved statuses" do
      expect(MentorRequest.statuses.keys).to match_array(%w[not_approved approved])
    end
  end

  describe "validations" do
    it "is invalid without first_name" do
      request = build(:mentor_request, first_name: nil)
      expect(request).not_to be_valid
    end

    it "is invalid without last_name" do
      request = build(:mentor_request, last_name: nil)
      expect(request).not_to be_valid
    end

    it "is invalid without email_address" do
      request = build(:mentor_request, email_address: nil)
      expect(request).not_to be_valid
    end

    it "is invalid with a duplicate email_address" do
      create(:mentor_request, email_address: "duplicate@example.com")
      duplicate = build(:mentor_request, email_address: "duplicate@example.com")
      expect(duplicate).not_to be_valid
    end
  end
end
