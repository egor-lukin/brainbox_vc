FactoryBot.define do
  factory :ai_model, class: "Ai::Model" do
    sequence(:model_id) { |n| "claude-sonnet-4-6-#{n}" }
    name { "Claude Sonnet 4.6" }
    provider { "anthropic" }
    family { "claude" }
    capabilities { [] }
    modalities { {} }
    context_window { 200_000 }
    max_output_tokens { 8192 }
    pricing { {} }
    metadata { {} }
  end
end
