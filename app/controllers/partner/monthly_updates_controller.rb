class Partner::MonthlyUpdatesController < Partner::BaseController
  before_action :set_startup, except: [ :create ]
  before_action :set_my_startup, only: [ :create ]

  def index
    @monthly_updates = @startup.monthly_updates.includes(:mentor_suggestions).order(created_at: :desc)
  end

  def new
    @monthly_update = MonthlyUpdate.new
  end

  def show
    @monthly_update = @startup.monthly_updates.find(params[:id])
  end

  def create
    file = params[:transcript_file]
    @monthly_update = MonthlyUpdate.new

    if file.nil? || file.size > 5.megabytes
      return render :new, status: :unprocessable_entity
    end

    content = file.read
    content = content.force_encoding("UTF-8")
    content = content.encode("UTF-8", invalid: :replace, undef: :replace)

    @monthly_update = @startup.monthly_updates.create!(raw_transcript_text: content)
    Workflows::MonthlyUpdateSummarizationWorkflowJob.perform_later(@monthly_update.id)
    redirect_to partner_startup_monthly_updates_path(@startup)
  end

  private

  def set_startup
    @startup = Startup.find(params[:startup_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def set_my_startup
    @startup = current_user.mentored_startups.find(params[:startup_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
