class MentorRequest < ApplicationRecord
  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
  enum :status, { not_approved: "not_approved", approved: "approved" }

  validates :first_name, :last_name, :email_address, presence: true
  validates :email_address, uniqueness: true

  def approve
    transaction do
      user = User.create!(
        role: :mentor,
        email_address: email_address,
        first_name: first_name,
        last_name: last_name,
        password: SecureRandom.hex(16)
      )
      MentorCard.create!(
        mentor: user,
        current_position: current_position,
        participation_format: participation_format,
        expertise: expertise,
        recommended_by: recommended_by
      )
      PasswordsMailer.reset(user).deliver_later
      update!(status: :approved)
    end
  end
end
