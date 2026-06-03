class UsersController < ApplicationController
  def show
    @startup_requests = Current.session.user.startup_requests.not_sent
    @startups = Current.session.user.startups
  end
end
