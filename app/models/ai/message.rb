class Ai::Message < ApplicationRecord
  acts_as_message chat: :ai_chat, chat_class: "Ai::Chat", tool_calls_foreign_key: :ai_message_id, model: :ai_model, model_class: "Ai::Model"
  has_many_attached :attachments

  alias_attribute :tool_call_id, :ai_tool_call_id
end
