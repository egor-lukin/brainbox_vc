require 'rails_helper'

RSpec.xdescribe "Mentor::Mentors", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/mentor/mentors/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /show" do
    it "returns http success" do
      get "/mentor/mentors/show"
      expect(response).to have_http_status(:success)
    end
  end
end
