class Startup < ApplicationRecord
  # TODO rename to founder
  belongs_to :user
  belongs_to :startup_request
  belongs_to :mentor, class_name: "User", optional: true
  belongs_to :mentor_matcher, class_name: "User", optional: true

  enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                    saas: "saas", marketplace: "marketplace", other: "other" }
  enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
  enum :tracking_status, { created: "created", ai_reviewed: "ai_reviewed",
                           reviewed: "reviewed", mentor_assigned: "mentor_assigned" }

  has_many :monthly_updates, dependent: :destroy

  store_accessor :request_data, :team_users, :round, :assessment, :goal,
                                :mrr, :clients_count, :main_question

  validates :team_users, :round, :assessment, :goal,
            :mrr, :clients_count, :main_question, presence: true

  def my?(user)
    mentor == user
  end
end
