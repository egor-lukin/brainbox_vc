class StartupRequest < ApplicationRecord
  belongs_to :user, optional: true

  enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                    saas: "saas", marketplace: "marketplace", other: "other" }
  enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
  enum :status, { not_sent: "not_sent", sent: "sent" }

  store_accessor :request_data,
    :founder_name, :age, :city, :previous_job, :strengths,
    :achievements, :experience_years, :launch_date,
    :team_size, :is_part_time, :current_results, :help_needed,
    :team_users, :round, :assessment, :goal,
    :mrr, :clients_count, :main_question

  validates :name, :description, :industry, presence: true
  validates :founder_name, :age, :city, :strengths, :achievements,
            :current_results, :help_needed, presence: true
  validates :team_users, :round, :assessment, :goal,
            :mrr, :clients_count, :main_question, presence: true

  validates :previous_job, length: { maximum: 25 }, allow_blank: true
  validates :strengths, length: { maximum: 90 }
end
