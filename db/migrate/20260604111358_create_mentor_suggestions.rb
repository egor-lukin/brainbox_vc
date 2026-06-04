class CreateMentorSuggestions < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_suggestions do |t|
      t.references :monthly_update, null: false, foreign_key: true
      t.references :mentor, null: false, foreign_key: { to_table: :users }
      t.text :hypotheses, null: false
      t.text :explanation, null: false
      t.integer :score, null: false

      t.timestamps
    end
  end
end
