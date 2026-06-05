require "rails_helper"

RSpec.describe "Admin::Dashboards", type: :request do
  describe "GET /admin/dashboard" do
    context "when not authenticated" do
      it "redirects to login" do
        get admin_dashboard_path
        expect(response).to redirect_to(login_path)
      end
    end

    context "when authenticated as non-admin" do
      let(:user) { create(:user, :partner_mentor) }

      it "redirects to root" do
        sign_in(user)
        get admin_dashboard_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as admin" do
      let(:admin) { create(:user, :admin) }

      it "returns 200" do
        sign_in(admin)
        get admin_dashboard_path
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
