class MonthlyUpdate < ApplicationRecord
  belongs_to :startup
  has_many :mentor_suggestions, dependent: :destroy

  enum :status, {
    created: "created",
    agent_processing_started: "agent_processing_started",
    agent_processing_completed: "agent_processing_completed",
    agent_processing_failed: "agent_processing_failed"
  }, default: :created
end
