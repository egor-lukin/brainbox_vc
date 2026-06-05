class MonthlyUpdate < ApplicationRecord
  include ActionView::RecordIdentifier

  belongs_to :startup
  has_many :mentor_suggestions, dependent: :destroy

  enum :status, {
    created: "created",
    agent_processing_started: "agent_processing_started",
    agent_processing_completed: "agent_processing_completed",
    agent_processing_failed: "agent_processing_failed"
  }, default: :created

  after_update_commit do
    broadcast_replace_to self,
      partial: "partner/monthly_updates/short_monthly_update",
      locals: { monthly_update: self }
    broadcast_replace_to [ self, :show ],
      target: dom_id(self, :show_content),
      partial: "partner/monthly_updates/monthly_update",
      locals: { monthly_update: self }
  end
end
