class AddUniquenessConstraintsToMentorModels < ActiveRecord::Migration[8.1]
  def change
    # Remove the existing non-unique index on mentor_id, add a unique one
    remove_index :mentor_cards, :mentor_id
    add_index :mentor_cards, :mentor_id, unique: true

    # Add index on mentor_requests.email_address (for lookup performance + uniqueness)
    add_index :mentor_requests, :email_address, unique: true
  end
end
