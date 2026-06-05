require 'rails_helper'

RSpec.xdescribe "Partner::Mentors", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/partner/mentors/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/partner/mentors/show"
      expect(response).to have_http_status(:success)
    end
  end
end
