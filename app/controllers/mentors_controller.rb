class MentorsController < ApplicationController
  allow_unauthenticated_access only: :show

  def show
    return redirect_to profile_path if authenticated?
    @user = User.new
  end
end
