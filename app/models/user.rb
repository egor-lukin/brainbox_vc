class User < ApplicationRecord
  generates_token_for :magic_login, expires_in: 15.minutes

  has_secure_password

  has_many :sessions, dependent: :destroy

  # TODO remove it
  has_many :startup_requests, dependent: :destroy

  has_many :startups, dependent: :destroy
  has_many :mentored_startups, class_name: "Startup", foreign_key: :mentor_id, dependent: :nullify
  has_one :mentor_card, foreign_key: :mentor_id, dependent: :destroy

  has_many :requests, class_name: "MentorSuggestion", foreign_key: :mentor_id, dependent: :nullify

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true, if: -> { independent_mentor? || partner_mentor? }

  enum :role, { founder: "founder", independent_mentor: "independent_mentor", partner_mentor: "partner_mentor", admin: "admin" }

  enum :confirmation_status, { not_approved: "not_approved", approved: "approved" }, default: :not_approved

  # TODO remove matcher info (admin only functionality)
  enum :mentor_matcher_status, {
    not_participated: "not_participated",
    active: "active",
    inactive: "inactive"
  }, default: :not_participated

  scope :suggested_mentors, -> { independent_mentor.or(partner_mentor) }
end
