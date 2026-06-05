FactoryBot.define do
  factory :startup_request do
    name { "My Startup" }
    site { "https://example.com" }
    description { "A great startup" }
    industry { "saas" }
    stage { "pre_seed" }
    status { "not_sent" }
    request_data do
      {
        "founder_name" => "Ivan Ivanov",
        "age" => "30",
        "city" => "Moscow",
        "strengths" => "product, sales",
        "achievements" => "grew MRR to 100k",
        "current_results" => "MVP launched",
        "help_needed" => "mentorship",
        "team_users" => "Alice, Bob",
        "round" => "1M",
        "assessment" => "10M",
        "goal" => "Expand to EU",
        "mrr" => "50000",
        "clients_count" => "100",
        "main_question" => "How to scale?"
      }
    end

    trait :with_all_fields do
      request_data do
        {
          "founder_name" => "Ivan Ivanov",
          "age" => "30",
          "city" => "Moscow",
          "previous_job" => "Engineer at Corp",
          "strengths" => "product, sales, tech",
          "achievements" => "grew MRR to 100k",
          "experience_years" => "3",
          "launch_date" => "06/2024",
          "team_size" => "4",
          "is_part_time" => "false",
          "current_results" => "MVP launched, 50 paying clients",
          "help_needed" => "mentorship, investments",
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
