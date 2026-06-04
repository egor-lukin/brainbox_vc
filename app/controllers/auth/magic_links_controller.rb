class Auth::MagicLinksController < ApplicationController
  allow_unauthenticated_access

  def new
  end

  def create
    user = User.find_by(email_address: params[:email_address])
    Auth::MagicLinkMailer.magic_link(user).deliver_now if user
    redirect_to new_auth_magic_link_path, notice: "If that email is registered, you will receive a sign-in link shortly."
  end

  def show
    user = User.find_by_token_for(:magic_login, params[:token])
    if user
      start_new_session_for(user)
      redirect_to after_authentication_url
    else
      redirect_to new_auth_magic_link_path, alert: "The link has expired or is invalid. Please request a new one."
    end
  end
end
