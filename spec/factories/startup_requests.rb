FactoryBot.define do
  factory :startup_request do
    association :user
    name { "My Startup" }
    site { "https://example.com" }
    description { "A great startup" }
    industry { "saas" }
    stage { "pre_seed" }
    status { "not_sent" }
    request_data { {} }

    trait :with_all_fields do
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
end
