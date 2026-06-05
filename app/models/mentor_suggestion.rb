class MentorSuggestion < ApplicationRecord
  belongs_to :monthly_update
  belongs_to :mentor, class_name: "User"

  delegate :startup, to: :monthly_update

  validates :score, numericality: { in: 0..100 }
end
