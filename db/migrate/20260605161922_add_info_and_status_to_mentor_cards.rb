class AddInfoAndStatusToMentorCards < ActiveRecord::Migration[8.1]
  def change
    add_column :mentor_cards, :info, :jsonb, default: {}, null: false
    add_column :mentor_cards, :status, :string, default: "pending", null: false
  end
end
