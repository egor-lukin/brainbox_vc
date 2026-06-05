require 'rails_helper'

RSpec.describe "Mentor::MentorCards", type: :request do
  describe "GET /mentor/mentor_card/edit" do
    it "redirects unauthenticated users to sign in" do
      get edit_mentor_mentor_card_path
      expect(response).to redirect_to(login_path)
    end

    it "redirects non-mentor users to root" do
      sign_in(create(:user))
      get edit_mentor_mentor_card_path
      expect(response).to redirect_to(root_path)
    end

    it "returns 200 for a mentor without a card (builds new one)" do
      sign_in(create(:user, :independent_mentor))
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end

    it "returns 200 for a mentor with an incomplete card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, mentor: mentor)
      sign_in(mentor)
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end

    it "returns 200 for a mentor with a completed card" do
      mentor = create(:user, :independent_mentor)
      create(:mentor_card, :completed, mentor: mentor)
      sign_in(mentor)
      get edit_mentor_mentor_card_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /mentor/mentor_card" do
    let(:mentor) { create(:user, :independent_mentor) }

    before { sign_in(mentor) }

    it "creates a mentor card for a mentor that has none" do
      expect {
        patch mentor_mentor_card_path, params: {
          mentor_card: { full_name: "Ivan Petrov" }
        }
      }.to change(MentorCard, :count).by(1)
    end

    it "updates info fields and saves them" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Anna Smirnova", city: "SPb" }
      }
      card = mentor.reload.mentor_card
      expect(card.full_name).to eq("Anna Smirnova")
      expect(card.city).to eq("SPb")
    end

    it "redirects to edit after a partial save" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Ivan" }
      }
      expect(response).to redirect_to(edit_mentor_mentor_card_path)
    end

    it "redirects to dashboard after completing the card" do
      completed_params = {
        full_name: "Ivan Petrov", age: "35", city: "Moscow",
        current_role: "CEO", strengths: "Strategy",
        achievements: "Built a team", entrepreneurship_years: "10",
        top_industries: "SaaS", has_mentoring_experience: "true",
        preferred_startup_industries: "B2B SaaS",
        available_2h_monthly: "true", open_to_board: "false",
        willing_to_invest: "false", interested_in_equity: "true",
        superpower: "Team building",
        preferred_stages: [ "seed" ], help_topics: [ "strategy" ]
      }
      patch mentor_mentor_card_path, params: { mentor_card: completed_params }
      expect(response).to redirect_to(mentor_dashboard_path)
    end

    it "sets status to completed when all required fields are present" do
      completed_params = {
        full_name: "Ivan Petrov", age: "35", city: "Moscow",
        current_role: "CEO", strengths: "Strategy",
        achievements: "Built a team", entrepreneurship_years: "10",
        top_industries: "SaaS", has_mentoring_experience: "true",
        preferred_startup_industries: "B2B SaaS",
        available_2h_monthly: "true", open_to_board: "false",
        willing_to_invest: "false", interested_in_equity: "true",
        superpower: "Team building",
        preferred_stages: [ "seed" ], help_topics: [ "strategy" ]
      }
      patch mentor_mentor_card_path, params: { mentor_card: completed_params }
      expect(mentor.reload.mentor_card.status).to eq("completed")
    end

    it "keeps status pending when required fields are missing" do
      patch mentor_mentor_card_path, params: {
        mentor_card: { full_name: "Ivan" }
      }
      expect(mentor.reload.mentor_card.status).to eq("pending")
    end
  end
end
