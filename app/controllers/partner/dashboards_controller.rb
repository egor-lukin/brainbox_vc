class Partner::DashboardsController < Partner::BaseController
  def show
    @startups = Startup.all
    @mentored_startups = current_user.mentored_startups
    @requests = current_user.requests
  end
end
