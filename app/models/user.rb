class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :startup_requests, dependent: :destroy
  has_many :startups, dependent: :destroy
  has_many :mentored_startups, class_name: "Startup", foreign_key: :mentor_id, dependent: :nullify
  has_one :mentor_card, foreign_key: :mentor_id, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :first_name, :last_name, presence: true, if: :mentor?

  enum :role, { founder: "founder", mentor: "mentor" }
  enum :mentor_matcher_status, {
    not_participated: "not_participated",
    active: "active",
    inactive: "inactive"
  }, default: :not_participated
end
