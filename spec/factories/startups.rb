FactoryBot.define do
  factory :startup do
    association :user
    association :startup_request, factory: [ :startup_request, :with_all_fields ]
    sequence(:name) { |n| "My Startup #{n}" }
    site { "https://example.com" }
    description { "A great startup" }
    industry { "saas" }
    stage { "pre_seed" }
    tracking_status { "created" }
    request_data do
      {
        "team_users" => "Alice, Bob",
        "round" => "1M",
        "assessment" => "10M",
        "goal" => "Expand to EU",
        "mrr" => "50000",
        "clients_count" => "100",
        "main_question" => "How to scale?"
      }
    end
  end
end
