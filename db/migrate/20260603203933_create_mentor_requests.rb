class CreateMentorRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :mentor_requests do |t|
      t.string :first_name
      t.string :last_name
      t.string :email_address, null: false, index: { unique: true }
      t.string :telegram
      t.string :current_position
      t.string :participation_format
      t.text :expertise
      t.string :recommended_by
      t.string :status, null: false

      t.timestamps
    end
  end
end
