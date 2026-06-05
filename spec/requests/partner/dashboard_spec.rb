require 'rails_helper'

RSpec.describe "Partner::Dashboards", type: :request do
  describe "GET /show" do
    let(:user) { create(:user, :partner_mentor) }

    context "when authenticated" do
      before do
        sign_in(user)
      end

      it "returns http success" do
        get partner_dashboard_path
        expect(response).to have_http_status(:success)
      end
    end
  end
end
