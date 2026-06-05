require 'rails_helper'

RSpec.xdescribe "Partner::Requests", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/partner/requests/index"
      expect(response).to have_http_status(:success)
    end
  end
end
