require 'rails_helper'

RSpec.describe "Users", type: :request do
  let(:user) { create(:user) }

  describe "GET /profile" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get profile_path
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "returns 200" do
        get profile_path
        expect(response).to have_http_status(:ok)
      end

      it "lists the user's startup_requests" do
        startup_request = create(:startup_request, user: user, name: "Draft Corp")
        get profile_path
        expect(response.body).to include("Draft Corp")
      end

      it "lists the user's startups" do
        startup = create(:startup, user: user, name: "Live Corp")
        get profile_path
        expect(response.body).to include("Live Corp")
      end
    end
  end
end
