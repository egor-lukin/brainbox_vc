require 'rails_helper'

RSpec.xdescribe "Partner::Transcripts", type: :request do
  describe "GET /show" do
    it "returns http success" do
      get "/partner/transcripts/show"
      expect(response).to have_http_status(:success)
    end
  end
end
