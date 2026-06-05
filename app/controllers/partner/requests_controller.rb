class Partner::RequestsController < Partner::BaseController
  def index
    @requests = current_user.requests
  end
end
