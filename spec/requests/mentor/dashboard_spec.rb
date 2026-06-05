require 'rails_helper'

RSpec.describe "Mentor::Dashboard", type: :request do
  describe "GET /mentor/dashboard" do
    it "redirects unauthenticated users to sign in" do
      get mentor_dashboard_path
      expect(response).to redirect_to(login_path)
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

    it "redirects independent_mentor without a completed card to card edit" do
      sign_in(create(:user, :independent_mentor))
      get mentor_dashboard_path
      expect(response).to redirect_to(edit_mentor_mentor_card_path)
    end

    it "redirects independent_mentor with a pending card to card edit" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      sign_in(mentor)
      get mentor_dashboard_path
      expect(response).to redirect_to(edit_mentor_mentor_card_path)
    end

    it "returns 200 for independent_mentor with a completed card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, :completed, mentor: mentor)
      sign_in(mentor)
      get mentor_dashboard_path
      expect(response).to have_http_status(:ok)
    end
  end
end
