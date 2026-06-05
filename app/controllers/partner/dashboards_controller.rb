class Partner::DashboardsController < Partner::BaseController
  def show
    @startups = Startup.all
    @mentored_startups
  end
end
