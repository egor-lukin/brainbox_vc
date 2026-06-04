require 'rails_helper'

RSpec.describe "Mentors", type: :request do
  describe "GET /mentor" do
    it "returns 200 without authentication" do
      get mentor_path
      expect(response).to have_http_status(:ok)
    end

    it "redirects to profile when user is already signed in" do
      user = create(:user, :mentor)
      sign_in(user)
      get mentor_path
      expect(response).to redirect_to(profile_path)
    end
  end
end
