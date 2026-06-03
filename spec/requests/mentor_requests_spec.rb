require 'rails_helper'

RSpec.describe "MentorRequests", type: :request do
  describe "GET /mentor_requests/new" do
    it "returns 200 without authentication" do
      get new_mentor_request_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /mentor_requests" do
    let(:valid_params) do
      {
        mentor_request: {
          first_name: "Jane",
          last_name: "Doe",
          email_address: "jane@example.com",
          telegram: "@janedoe",
          current_position: "CTO at ACME",
          participation_format: "time_on_equity",
          expertise: "SaaS scaling",
          recommended_by: "John Smith"
        }
      }
    end

    it "creates a MentorRequest and redirects to the form" do
      expect { post mentor_requests_path, params: valid_params }.to change(MentorRequest, :count).by(1)
      expect(response).to redirect_to(new_mentor_request_path)
    end

    it "saves the request with status not_approved" do
      post mentor_requests_path, params: valid_params
      expect(MentorRequest.last.status).to eq("not_approved")
    end

    it "renders the form with unprocessable_entity on invalid params" do
      post mentor_requests_path, params: { mentor_request: { first_name: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
