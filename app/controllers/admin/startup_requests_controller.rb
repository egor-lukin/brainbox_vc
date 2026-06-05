class Admin::StartupRequestsController < Admin::BaseController
  def index
    @startup_requests = StartupRequest.all
  end

  def show
    @startup_request = StartupRequest.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
