require 'rails_helper'

RSpec.describe "Mentor::Dashboard", type: :request do
  describe "GET /mentor/dashboard" do
    it "redirects unauthenticated users to sign in" do
      get mentor_dashboard_path
      expect(response).to redirect_to(new_session_path)
    end

    it "redirects founder users to root" do
      sign_in(create(:user))
      get mentor_dashboard_path
      expect(response).to redirect_to(root_path)
    end

    it "redirects partner_mentor users to root" do
      sign_in(create(:user, :partner_mentor))
      get mentor_dashboard_path
      expect(response).to redirect_to(root_path)
    end

    it "returns 200 for independent_mentor users" do
      sign_in(create(:user, :independent_mentor))
      get mentor_dashboard_path
      expect(response).to have_http_status(:ok)
    end
  end
end
