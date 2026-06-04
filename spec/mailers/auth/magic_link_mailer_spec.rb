require 'rails_helper'

RSpec.describe Auth::MagicLinkMailer, type: :mailer do
  let(:user) { create(:user, :independent_mentor) }

  describe "#magic_link" do
    let(:mail) { described_class.magic_link(user) }

    it "sends to the user's email address" do
      expect(mail.to).to eq([ user.email_address ])
    end

    it "has a subject" do
      expect(mail.subject).to eq("Sign in to BrainBox VC")
    end

    it "includes the magic link URL in the body" do
      token = user.generate_token_for(:magic_login)
      allow(user).to receive(:generate_token_for).with(:magic_login).and_return(token)
      expected_url = auth_magic_link_url(token: token)
      expect(mail.html_part.body.to_s).to include(expected_url)
    end
  end
end
