FactoryBot.define do
  factory :mentor_card do
    association :mentor, factory: [ :user, :independent_mentor ]
    current_position { "Partner at Example VC" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling and go-to-market" }
    recommended_by { "John Smith" }

    trait :completed do
      full_name { "Ivan Petrov" }
      age { "35" }
      city { "Moscow" }
      current_role { "CEO at StartupX" }
      strengths { "Strategy, product, fundraising" }
      achievements { "Raised $5M Series A, scaled team 0→40" }
      entrepreneurship_years { "10" }
      top_industries { "SaaS, Fintech, EdTech" }
      has_mentoring_experience { "true" }
      preferred_startup_industries { "B2B SaaS, marketplace" }
      available_2h_monthly { "true" }
      open_to_board { "false" }
      willing_to_invest { "false" }
      interested_in_equity { "true" }
      superpower { "Building high-performance teams from scratch" }
      preferred_stages { [ "seed", "Series A" ] }
      help_topics { [ "strategy", "fundraising" ] }
    end
  end
end
