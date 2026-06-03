class CreateMentorCards < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_cards do |t|
      t.integer :mentor_id, null: false
      t.string :current_position
      t.string :participation_format
      t.text :expertise
      t.string :recommended_by

      t.timestamps
    end
    add_index :mentor_cards, :mentor_id
    add_foreign_key :mentor_cards, :users, column: :mentor_id
  end
end
