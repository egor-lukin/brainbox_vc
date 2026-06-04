class Mentor::BaseController < ApplicationController
  before_action :require_mentor!

  private

  def require_mentor!
    redirect_to root_path unless Current.session.user.mentor?
  end
end
