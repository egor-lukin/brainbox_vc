class Mentor::BaseController < ApplicationController
  before_action :require_independent_mentor!
  before_action :require_mentor_card!

  layout "mentor"

  private

  def require_independent_mentor!
    redirect_to root_path unless Current.session.user.independent_mentor?
  end

  def require_mentor_card!
    card = Current.session.user.mentor_card
    redirect_to edit_mentor_mentor_card_path unless card&.completed?
  end
end
