require 'rails_helper'

RSpec.describe "Startups", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "POST /startups" do
    let(:startup_request) { create(:startup_request, :with_all_fields, user: user) }
    let(:other_request) { create(:startup_request, :with_all_fields, user: other_user) }

    context "when unauthenticated" do
      it "redirects to sign in" do
        post startups_path, params: { startup_request_id: startup_request.id }
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "creates a startup, marks request as sent, and redirects to show" do
        post startups_path, params: { startup_request_id: startup_request.id }
        startup = user.startups.last
        expect(startup).to be_present
        expect(startup_request.reload.status).to eq("sent")
        expect(response).to redirect_to(startup_path(startup))
      end

      it "renders unprocessable_entity when required request_data fields are missing" do
        empty_request = create(:startup_request, user: user, request_data: {})
        post startups_path, params: { startup_request_id: empty_request.id }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns 404 for another user's startup_request" do
        post startups_path, params: { startup_request_id: other_request.id }
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /startups/:id" do
    let(:startup) { create(:startup, user: user) }
    let(:other_startup) { create(:startup, user: other_user) }

    context "when unauthenticated" do
      it "redirects to sign in" do
        get startup_path(startup)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "returns 200 and includes tracking_status" do
        get startup_path(startup)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("created")
      end

      it "returns 404 for another user's startup" do
        get startup_path(other_startup)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
