require 'rails_helper'

RSpec.describe "Partner::Startups", type: :request do
  let(:partner) { create(:user, :partner_mentor) }
  let(:startup) { create(:startup, mentor: partner) }

  describe "GET /partner/startups" do
    it "redirects unauthenticated users to sign in" do
      get partner_startups_path
      expect(response).to redirect_to(login_path)
    end

    it "redirects independent_mentor users to root" do
      sign_in(create(:user, :independent_mentor))
      get partner_startups_path
      expect(response).to redirect_to(root_path)
    end

    it "returns 200 for partner_mentor users" do
      sign_in(partner)
      get partner_startups_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /partner/startups/:id" do
    it "returns 200 for a mentor's own startup" do
      sign_in(partner)
      get partner_startup_path(startup)
      expect(response).to have_http_status(:ok)
    end
  end
end
