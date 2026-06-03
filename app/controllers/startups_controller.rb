class StartupsController < ApplicationController
  layout "startup", only: [ :show ]

  def create
    startup_request = Current.session.user.startup_requests.find(params[:startup_request_id])
    @startup = Startup.new(
      user: Current.session.user,
      startup_request: startup_request,
      name: startup_request.name,
      site: startup_request.site,
      description: startup_request.description,
      industry: startup_request.industry,
      stage: startup_request.stage,
      team_users: startup_request.team_users,
      round: startup_request.round,
      assessment: startup_request.assessment,
      goal: startup_request.goal,
      mrr: startup_request.mrr,
      clients_count: startup_request.clients_count,
      main_question: startup_request.main_question
    )
    ActiveRecord::Base.transaction do
      @startup.save!
      startup_request.update!(status: :sent)
    end
    redirect_to startup_path(@startup)
  rescue ActiveRecord::RecordInvalid
    @startup_request = startup_request
    render "startup_requests/edit", status: :unprocessable_entity
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def show
    @startup = Current.session.user.startups.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end
end
