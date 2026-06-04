class AddMentorToStartups < ActiveRecord::Migration[8.1]
  def change
    add_reference :startups, :mentor, foreign_key: { to_table: :users }
    add_reference :startups, :mentor_matcher, foreign_key: { to_table: :users }
  end
end
