class Partner::BaseController < ApplicationController
  before_action :require_partner_mentor!

  layout "partner"

  private

  def require_partner_mentor!
    redirect_to root_path unless Current.session.user.partner_mentor?
  end
end
