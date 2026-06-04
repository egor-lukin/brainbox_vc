class Auth::MagicLinksController < ApplicationController
  allow_unauthenticated_access

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])
    Auth::MagicLinkMailer.magic_link(user).deliver_now if user
    redirect_to new_auth_magic_link_path, notice: "If that email is registered, you will receive a sign-in link shortly."
  end
end
