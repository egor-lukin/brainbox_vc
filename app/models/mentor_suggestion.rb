class MentorSuggestion < ApplicationRecord
  belongs_to :monthly_update
  belongs_to :mentor, class_name: "User"

  validates :score, numericality: { in: 0..100 }
end
