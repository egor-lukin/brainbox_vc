module AuthenticationHelpers
  def sign_in(user)
    session_record = user.sessions.create!(user_agent: "RSpec", ip_address: "127.0.0.1")
    signed_value = Rails.application.message_verifier("signed cookie").generate(session_record.id)
    cookies[:session_id] = signed_value
  end
end

RSpec.configure do |config|
  config.include AuthenticationHelpers, type: :request
end
