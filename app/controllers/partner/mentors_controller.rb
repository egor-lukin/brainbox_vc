class Partner::MentorsController < Partner::BaseController
  def index
    @mentors = User.suggested_mentors
  end

  def show
    @mentor = User.suggested_mentors.find(params[:id])
  end
end
