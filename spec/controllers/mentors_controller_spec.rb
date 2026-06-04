require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  describe "GET /mentor" do
    it "returns 200 without authentication" do
      get mentor_path
      expect(response).to have_http_status(:ok)
    end

    it "redirects to profile when user is already signed in" do
      user = create(:user, :independent_mentor)
      sign_in(user)
      get mentor_path
      expect(response).to redirect_to(profile_path)
    end
  end

  describe "POST /mentor" do
    let(:valid_params) do
      {
        user: {
          email_address: "mentor@example.com",
          first_name: "John",
          last_name: "Smith"
        }
      }
    end

    it "creates a user with independent_mentor role and not_approved status" do
      post mentor_path, params: valid_params
      user = User.last
      expect(user.role).to eq("independent_mentor")
      expect(user.confirmation_status).to eq("not_approved")
    end

    it "sends a magic link email" do
      expect { post mentor_path, params: valid_params }
        .to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "redirects to mentor_path on success" do
      post mentor_path, params: valid_params
      expect(response).to redirect_to(mentor_path)
    end

    it "renders show with unprocessable_entity on invalid params" do
      post mentor_path, params: { user: { email_address: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
