require 'rails_helper'

RSpec.xdescribe "Mentor::Requests", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/mentor/requests/index"
      expect(response).to have_http_status(:success)
    end
  end
end
