require "rails_helper"

RSpec.describe "Admin::Chats", type: :request do
  let(:admin) { create(:user, :admin) }
  let!(:chat) { create(:ai_chat) }

  describe "GET /admin/chats" do
    context "when not authenticated" do
      it "redirects to login" do
        get admin_chats_path
        expect(response).to redirect_to(login_path)
      end
    end

    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_chats_path
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "GET /admin/chats/:id" do
    context "when authenticated as admin" do
      it "returns 200" do
        sign_in(admin)
        get admin_chat_path(chat)
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
