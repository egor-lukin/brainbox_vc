class Admin::DashboardsController < Admin::BaseController
  def show
    @token_spent = Ai::Chat.includes(:ai_messages).sum { |c| c.cost.total.to_f }
    @new_requests = StartupRequest.count
  end
end
