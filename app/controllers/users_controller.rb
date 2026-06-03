class UsersController < ApplicationController
  def show
    @startup_requests = Current.session.user.startup_requests
    @startups = Current.session.user.startups
  end
end
