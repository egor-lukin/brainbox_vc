class CreateToolCalls < ActiveRecord::Migration[8.1]
  def change
    create_table :ai_tool_calls do |t|
      t.string :ai_tool_call_id, null: false
      t.string :name, null: false
      t.text :thought_signature

      t.json :arguments, default: {}

      t.timestamps
    end

    add_index :ai_tool_calls, :ai_tool_call_id, unique: true
    add_index :ai_tool_calls, :name
  end
end
