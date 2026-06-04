class MentorRequestsController < ApplicationController
  allow_unauthenticated_access

  def new
    @mentor_request = MentorRequest.new
  end

  def create
    @mentor_request = MentorRequest.new(mentor_request_params)
    if @mentor_request.save
      redirect_to new_mentor_request_path, notice: "Your application has been submitted. We will be in touch."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def mentor_request_params
    params.require(:mentor_request).permit(
      :first_name, :last_name, :email_address, :telegram,
      :current_position, :participation_format, :expertise, :recommended_by
    )
  end
end
