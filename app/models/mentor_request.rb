class MentorRequest < ApplicationRecord
  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
  enum :status, { not_approved: "not_approved", approved: "approved" }, default: :not_approved

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, :email_address, presence: true
  validates :email_address, uniqueness: true
  validates :participation_format, presence: true

  def approve
    raise "MentorRequest is already approved" if approved?

    new_user = nil
    transaction do
      new_user = User.create!(
        role: :independent_mentor,
        email_address: email_address,
        first_name: first_name,
        last_name: last_name,
        password: SecureRandom.hex(16)
      )
      MentorCard.create!(
        mentor: new_user,
        current_position: current_position,
        participation_format: participation_format,
        expertise: expertise,
        recommended_by: recommended_by
      )
      update!(status: :approved)
    end
    PasswordsMailer.reset(new_user).deliver_later
  end
end
