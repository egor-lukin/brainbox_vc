FactoryBot.define do
  factory :mentor_card do
    association :mentor, factory: [ :user, :independent_mentor ]
    current_position { "Partner at Example VC" }
    participation_format { "time_on_equity" }
    expertise { "SaaS scaling and go-to-market" }
    recommended_by { "John Smith" }
  end
end
