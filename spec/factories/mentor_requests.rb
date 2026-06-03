FactoryBot.define do
  factory :mentor_request do
    sequence(:email_address) { |n| "applicant#{n}@example.com" }
    first_name { "Jane" }
    last_name { "Doe" }
    telegram { "@janedoe" }
    current_position { "CTO at ACME" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling" }
    recommended_by { "John Smith" }
    status { "not_approved" }
  end
end
