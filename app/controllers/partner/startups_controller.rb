class Partner::StartupsController < Partner::BaseController
  def index
    @startups = Current.session.user.mentored_startups
  end

  def show
    @startup = Current.session.user.mentored_startups.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
