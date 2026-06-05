class Admin::ChatsController < Admin::BaseController
  def index
    @chats = Ai::Chat.includes(:ai_messages).all
  end

  def show
    @chat = Ai::Chat.includes(:ai_messages).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
