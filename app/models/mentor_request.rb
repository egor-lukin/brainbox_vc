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
end
