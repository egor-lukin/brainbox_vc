require 'rails_helper'

RSpec.describe "Mentor::MonthlyUpdates", type: :request do
  let(:mentor) { create(:user, :independent_mentor) }
  let(:founder) { create(:user) }
  let!(:startup) { create(:startup, user: founder, mentor: mentor) }
  let!(:monthly_update) { create(:monthly_update, startup: startup) }

  describe "GET /mentor/startups/:startup_id/monthly_updates" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get mentor_startup_monthly_updates_path(startup)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 and includes monthly update status" do
        get mentor_startup_monthly_updates_path(startup)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(monthly_update.status)
      end

      it "returns 404 for startup not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startup_monthly_updates_path(other_startup)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /mentor/startups/:startup_id/monthly_updates/new" do
    context "when authenticated as founder (not mentor)" do
      before { sign_in(founder) }

      it "redirects to root" do
        get new_mentor_startup_monthly_update_path(startup)
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200" do
        get new_mentor_startup_monthly_update_path(startup)
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "POST /mentor/startups/:startup_id/monthly_updates" do
    context "when authenticated as founder (not mentor)" do
      before { sign_in(founder) }

      it "redirects to root" do
        post mentor_startup_monthly_updates_path(startup)
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      let(:txt_file) { fixture_file_upload("transcript.txt", "text/plain") }

      it "creates a monthly update and enqueues the workflow job" do
        expect {
          post mentor_startup_monthly_updates_path(startup),
               params: { transcript_file: txt_file }
        }.to have_enqueued_job(Workflows::MonthlyUpdateSummarizationWorkflowJob)

        new_update = startup.monthly_updates.last
        expect(new_update.raw_transcript_text).to be_present
        expect(response).to redirect_to(mentor_startup_monthly_updates_path(startup))
      end

      it "returns unprocessable_entity when no file is provided" do
        post mentor_startup_monthly_updates_path(startup), params: {}
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns unprocessable_entity for file over 5MB" do
        large_content = "x" * (5.megabytes + 1)
        large_file = Rack::Test::UploadedFile.new(
          StringIO.new(large_content), "text/plain", original_filename: "large.txt"
        )
        post mentor_startup_monthly_updates_path(startup),
             params: { transcript_file: large_file }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
