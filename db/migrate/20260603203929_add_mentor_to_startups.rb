class AddMentorToStartups < ActiveRecord::Migration[8.1]
  def change
    add_column :startups, :mentor_id, :integer
    add_index :startups, :mentor_id
    add_column :startups, :mentor_matcher_id, :integer
    add_index :startups, :mentor_matcher_id
    add_foreign_key :startups, :users, column: :mentor_id
    add_foreign_key :startups, :users, column: :mentor_matcher_id
  end
end
