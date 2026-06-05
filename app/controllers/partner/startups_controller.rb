class Partner::StartupsController < Partner::BaseController
  def index
    @startups = Startup.all
  end

  def show
    @startup = Startup.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
