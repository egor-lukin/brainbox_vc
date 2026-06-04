FactoryBot.define do
  factory :ai_message, class: "Ai::Message" do
    association :ai_chat
    role { "user" }
    content { "Hello, how can you help me today?" }

    trait :assistant do
      role { "assistant" }
      content { "I can help you with many tasks." }
      input_tokens { 10 }
      output_tokens { 20 }
    end

    trait :system do
      role { "system" }
      content { "You are a helpful assistant." }
    end
  end
end
