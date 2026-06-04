FactoryBot.define do
  factory :ai_chat, class: "Ai::Chat" do
    association :ai_model
    agent_type { :matcher_agent }

    trait :summary_agent do
      agent_type { :summary_agent }
    end
  end
end
