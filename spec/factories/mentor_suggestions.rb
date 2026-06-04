FactoryBot.define do
  factory :mentor_suggestion do
    association :monthly_update
    association :mentor, factory: [ :user, :independent_mentor ]
    hypotheses { "Pricing model needs adjustment" }
    explanation { "This mentor has expertise in SaaS pricing" }
    score { 85 }
  end
end
