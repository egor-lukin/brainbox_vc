FactoryBot.define do
  factory :ai_tool_call, class: "Ai::ToolCall" do
    association :ai_message
    sequence(:ai_tool_call_id) { |n| "tool_call_#{n}" }
    name { "search_web" }
    arguments { {} }
  end
end
