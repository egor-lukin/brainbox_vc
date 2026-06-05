class StartupRequestsController < ApplicationController
  allow_unauthenticated_access

  def new
    @startup_request = StartupRequest.build
  end

  def create
    @startup_request = StartupRequest.build(startup_request_params)
    if @startup_request.save
      redirect_to root_path, notice: "Request sent"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def startup_request_params
    params.require(:startup_request).permit(
      :name, :site, :description, :industry, :stage,
      :founder_name, :age, :city, :previous_job, :strengths,
      :achievements, :experience_years, :launch_date,
      :team_size, :is_part_time, :current_results, :help_needed,
      :round, :assessment, :goal, :mrr, :clients_count, :main_question,
      team_users: [ :first_name, :last_name ]
    )
  end
end
