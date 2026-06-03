class StartupRequestsController < ApplicationController
  before_action :set_startup_request, only: [ :edit, :update ]

  def new
    @startup_request = Current.session.user.startup_requests.build
  end

  def create
    @startup_request = Current.session.user.startup_requests.build(startup_request_params)
    if @startup_request.save
      redirect_to edit_startup_request_path(@startup_request)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @startup_request.update(startup_request_params)
      redirect_to edit_startup_request_path(@startup_request)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_startup_request
    @startup_request = Current.session.user.startup_requests.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def startup_request_params
    params.require(:startup_request).permit(
      :name, :site, :description, :industry, :stage,
      :team_users, :round, :assessment, :goal, :mrr, :clients_count, :main_question
    )
  end
end
