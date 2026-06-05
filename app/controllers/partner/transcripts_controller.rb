class Partner::TranscriptsController < Partner::BaseController
  before_action :set_startup
  before_action :set_monthly_update

  def show
    @transcript = @monthly_update.raw_transcript_text
  end

  private

  def set_startup
    @startup = Startup.find(params[:startup_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def set_monthly_update
    @monthly_update = @startup.monthly_updates.find(params[:monthly_update_id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
