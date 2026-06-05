class Mentor::BaseController < ApplicationController
  before_action :require_independent_mentor!

  layout "mentor"

  private

  def require_independent_mentor!
    redirect_to root_path unless Current.session.user.independent_mentor?
  end
end
