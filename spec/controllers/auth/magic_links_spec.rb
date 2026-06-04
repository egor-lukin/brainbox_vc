require 'rails_helper'

RSpec.describe "Auth::MagicLinks", type: :request do
  describe "GET /auth/magic_links/new" do
    it "returns 200 without authentication" do
      get new_auth_magic_link_path
      expect(response).to have_http_status(:ok)
    end
  end
end
