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

    it "is invalid without participation_format" do
      request = build(:mentor_request, participation_format: nil)
      expect(request).not_to be_valid
    end

    it "normalizes email_address to lowercase" do
      request = build(:mentor_request, email_address: "JANE@EXAMPLE.COM")
      expect(request.email_address).to eq("jane@example.com")
    end
  end

  describe "#approve" do
    subject(:mentor_request) { create(:mentor_request) }

    it "creates a mentor User with the request's name and email" do
      expect { mentor_request.approve }.to change(User, :count).by(1)
      user = User.find_by(email_address: mentor_request.email_address)
      expect(user.role).to eq("independent_mentor")
      expect(user.first_name).to eq(mentor_request.first_name)
      expect(user.last_name).to eq(mentor_request.last_name)
    end

    it "creates a MentorCard linked to the new user" do
      expect { mentor_request.approve }.to change(MentorCard, :count).by(1)
      user = User.find_by(email_address: mentor_request.email_address)
      card = user.mentor_card
      expect(card.current_position).to eq(mentor_request.current_position)
      expect(card.participation_format).to eq(mentor_request.participation_format)
      expect(card.expertise).to eq(mentor_request.expertise)
      expect(card.recommended_by).to eq(mentor_request.recommended_by)
    end

    it "sends a password reset email to the new user" do
      mailer = instance_double(ActionMailer::MessageDelivery, deliver_later: true)
      allow(PasswordsMailer).to receive(:reset).and_return(mailer)
      mentor_request.approve
      expect(PasswordsMailer).to have_received(:reset).with(an_instance_of(User))
    end

    it "marks itself as approved" do
      mentor_request.approve
      expect(mentor_request.reload.status).to eq("approved")
    end

    it "rolls back all changes if user creation fails" do
      allow(User).to receive(:create!).and_raise(ActiveRecord::RecordInvalid.new(User.new))
      expect { mentor_request.approve }.to raise_error(ActiveRecord::RecordInvalid)
      expect(MentorCard.count).to eq(0)
      expect(mentor_request.reload.status).to eq("not_approved")
    end

    it "raises if already approved" do
      mentor_request.approve
      expect { mentor_request.approve }.to raise_error(RuntimeError, "MentorRequest is already approved")
    end

    it "does not send email if the status update fails" do
      allow_any_instance_of(MentorRequest).to receive(:update!).and_raise(ActiveRecord::RecordInvalid.new(MentorRequest.new))
      mailer = instance_double(ActionMailer::MessageDelivery, deliver_later: true)
      allow(PasswordsMailer).to receive(:reset).and_return(mailer)
      expect { mentor_request.approve }.to raise_error(ActiveRecord::RecordInvalid)
      expect(PasswordsMailer).not_to have_received(:reset)
      expect(User.count).to eq(0)
    end
  end
end
