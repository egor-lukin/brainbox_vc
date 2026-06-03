class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :startup_requests, dependent: :destroy
  has_many :startups, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  enum :role, { founder: "founder" }
end
