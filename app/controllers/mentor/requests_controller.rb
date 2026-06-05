class Mentor::RequestsController < Mentor::BaseController
  def index
    @requests = current_user.requests
  end
end
