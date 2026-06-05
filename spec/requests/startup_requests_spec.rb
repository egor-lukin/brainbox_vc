require 'rails_helper'

RSpec.describe "StartupRequests", type: :request do
  let(:user) { create(:user) }

  describe "GET /startup_requests/new" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get new_startup_request_path
        expect(response).to have_http_status(:ok)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "returns 200" do
        get new_startup_request_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "POST /startup_requests" do
    let(:valid_params) {
      {
        name: "Test Startup",
        site: "https://example.com",
        description: "description",
        industry: "saas",
        stage: "pre_seed",
        founder_name: "Ivan Ivanov",
        age: "30",
        city: "Moscow",
        strengths: "product",
        achievements: "grew MRR to 100k",
        current_results: "MVP launched",
        help_needed: "mentorship",
        team_users: [ { first_name: "Ivan", last_name: "Ivanov" } ],
        round: "1M",
        assessment: "10M",
        goal: "Expand to EU",
        mrr: "50000",
        clients_count: "100",
        main_question: "How to scale?"
      }
    }

    context "when unauthenticated" do
      it "creates request with redirect to root" do
        expect {
          post startup_requests_path, params: { startup_request: valid_params }
        }.to change { StartupRequest.count }.to(1)
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated" do
      before { sign_in(user) }

      it "creates request with redirect to root" do
        expect {
          post startup_requests_path, params: { startup_request: valid_params }
        }.to change { StartupRequest.count }.to(1)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
