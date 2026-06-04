require 'rails_helper'

RSpec.describe "Auth::MagicLinks", type: :request do
  describe "GET /auth/magic_links/new" do
    it "returns 200 without authentication" do
      get new_auth_magic_link_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /auth/magic_links" do
    let!(:user) { create(:user, :independent_mentor) }

    it "sends magic link email when user exists" do
      expect { post auth_magic_links_path, params: { email_address: user.email_address } }
        .to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it "redirects to new_auth_magic_link_path" do
      post auth_magic_links_path, params: { email_address: user.email_address }
      expect(response).to redirect_to(new_auth_magic_link_path)
    end

    it "redirects without error even when email is not registered" do
      post auth_magic_links_path, params: { email_address: "nobody@example.com" }
      expect(response).to redirect_to(new_auth_magic_link_path)
    end
  end

  describe "GET /auth/magic_links/:token" do
    let(:user) { create(:user, :independent_mentor) }

    it "signs in the user and redirects to root when token is valid" do
      token = user.generate_token_for(:magic_login)
      get auth_magic_link_path(token: token)
      expect(response).to redirect_to(root_path)
      expect(user.sessions.count).to eq(1)
    end

    it "redirects to new_auth_magic_link_path when token is invalid" do
      get auth_magic_link_path(token: "bad-token")
      expect(response).to redirect_to(new_auth_magic_link_path)
    end

    it "redirects to new_auth_magic_link_path when token is expired" do
      token = nil
      travel_to(20.minutes.ago) { token = user.generate_token_for(:magic_login) }
      get auth_magic_link_path(token: token)
      expect(response).to redirect_to(new_auth_magic_link_path)
    end
  end
end
