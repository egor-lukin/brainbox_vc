class StartupRequest < ApplicationRecord
  belongs_to :user

  enum :industry, { fintech: "fintech", edtech: "edtech", healthtech: "healthtech",
                    saas: "saas", marketplace: "marketplace", other: "other" }
  enum :stage, { pre_seed: "pre_seed", seed: "seed", series_a: "series_a" }
  enum :status, { not_sent: "not_sent", sent: "sent" }

  store_accessor :request_data, :team_users, :round, :assessment, :goal,
                                :mrr, :clients_count, :main_question
end
