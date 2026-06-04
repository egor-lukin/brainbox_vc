class Auth::MagicLinkMailer < ApplicationMailer
  def magic_link(user)
    @user = user
    @magic_link_url = auth_magic_link_url(token: user.generate_token_for(:magic_login))
    mail to: user.email_address, subject: "Sign in to BrainBox VC"
  end
end
