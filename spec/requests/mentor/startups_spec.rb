# spec/requests/mentor/startups_spec.rb
require 'rails_helper'

RSpec.describe "Mentor::Startups", type: :request do
  let(:mentor) { create(:user, :independent_mentor) }
  let(:founder) { create(:user) }
  let!(:startup) { create(:startup, user: founder, mentor: mentor) }

  describe "GET /mentor/startups" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get mentor_startups_path
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated as founder (not mentor)" do
      before { sign_in(founder) }

      it "redirects to root" do
        get mentor_startups_path
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 and lists mentored startups" do
        get mentor_startups_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(startup.name)
      end

      it "does not list startups not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startups_path
        expect(response.body).not_to include(other_startup.name)
      end
    end
  end

  describe "GET /mentor/startups/:id" do
    context "when unauthenticated" do
      it "redirects to sign in" do
        get mentor_startup_path(startup)
        expect(response).to redirect_to(new_session_path)
      end
    end

    context "when authenticated as founder (not mentor)" do
      before { sign_in(founder) }

      it "redirects to root" do
        get mentor_startup_path(startup)
        expect(response).to redirect_to(root_path)
      end
    end

    context "when authenticated as mentor" do
      before { sign_in(mentor) }

      it "returns 200 for a mentored startup" do
        get mentor_startup_path(startup)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(startup.name)
      end

      it "returns 404 for startup not assigned to this mentor" do
        other_startup = create(:startup, user: founder)
        get mentor_startup_path(other_startup)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
