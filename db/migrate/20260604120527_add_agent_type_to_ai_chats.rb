class AddAgentTypeToAiChats < ActiveRecord::Migration[8.1]
  def change
    add_column :ai_chats, :agent_type, :string
  end
end
