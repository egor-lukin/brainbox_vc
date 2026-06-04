class CreateMentorCards < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_cards do |t|
      t.references :mentor, foreign_key: { to_table: :users }, index: { unique: true }, null: false
      t.string :current_position
      t.string :participation_format
      t.text :expertise
      t.string :recommended_by

      t.timestamps
    end
  end
end
