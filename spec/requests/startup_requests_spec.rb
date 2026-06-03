require 'rails_helper'

RSpec.describe "StartupRequests", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "GET /startup_requests/new" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get new_startup_request_path
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "returns 200" do
        get new_startup_request_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "POST /startup_requests" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        post startup_requests_path, params: { startup_request: { name: "Test" } }
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "creates a draft with status not_sent and redirects to edit" do
        post startup_requests_path, params: { startup_request: { name: "Test Startup", industry: "saas", stage: "pre_seed" } }
        startup_request = user.startup_requests.last
        expect(startup_request.status).to eq("not_sent")
        expect(response).to redirect_to(edit_startup_request_path(startup_request))
      end
    end
  end

  describe "GET /startup_requests/:id/edit" do
    let(:startup_request) { create(:startup_request, user: user) }
    let(:other_request) { create(:startup_request, user: other_user) }

    context "when unauthenticated" do
      it "redirects to sign in" do
        get edit_startup_request_path(startup_request)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "returns 200 for own request" do
        get edit_startup_request_path(startup_request)
        expect(response).to have_http_status(:ok)
      end

      it "returns 404 for another user's request" do
        get edit_startup_request_path(other_request)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /startup_requests/:id" do
    let(:startup_request) { create(:startup_request, user: user) }
    let(:other_request) { create(:startup_request, user: other_user) }

    context "when unauthenticated" do
      it "redirects to sign in" do
        patch startup_request_path(startup_request), params: { startup_request: { name: "Updated" } }
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "updates the draft and redirects to edit" do
        patch startup_request_path(startup_request), params: { startup_request: { name: "Updated Name" } }
        expect(startup_request.reload.name).to eq("Updated Name")
        expect(response).to redirect_to(edit_startup_request_path(startup_request))
      end

      it "returns 404 for another user's request" do
        patch startup_request_path(other_request), params: { startup_request: { name: "Updated" } }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
