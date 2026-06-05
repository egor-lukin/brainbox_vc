require "rails_helper"

RSpec.describe "Admin::StartupRequests", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:startup_request) { create(:startup_request, :with_all_fields) }

  describe "GET /admin/startup_requests" do
    context "when not authenticated" do
      it "redirects to login" do
        get admin_startup_requests_path
        expect(response).to redirect_to(login_path)
      end
    end

    context "when authenticated as non-admin" do
      let(:non_admin) { create(:user, :partner_mentor) }

      it "redirects to root" do
        sign_in(non_admin)
        get admin_startup_requests_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_startup_requests_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "GET /admin/startup_requests/:id" do
    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_startup_request_path(startup_request)
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
