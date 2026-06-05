class MentorsController < ApplicationController
  allow_unauthenticated_access only: %i[show create]

  def show
    return redirect_to profile_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(mentor_params)
    @user.role = :independent_mentor
    @user.confirmation_status = :not_approved
    @user.password = SecureRandom.hex(32)

    if @user.save
      Auth::MagicLinkMailer.magic_link(@user).deliver_now
      redirect_to mentor_path, notice: "Check your email to sign in."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def mentor_params
    params.require(:user).permit(:email_address, :first_name, :last_name)
  end
end
