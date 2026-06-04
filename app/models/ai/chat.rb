class Ai::Chat < ApplicationRecord
  acts_as_chat messages: :ai_messages, message_class: "Ai::Message", messages_foreign_key: :ai_chat_id, model: :ai_model, model_class: "Ai::Model"

  enum :agent_type, {
         matcher_agent: "matcher_agent",
         summary_agent: "summary_agent"
       }
end
