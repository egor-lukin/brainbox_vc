class CreateStartupRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :startup_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :site
      t.string :description
      t.string :industry
      t.string :stage
      t.json :request_data
      t.string :status, default: "not_sent", null: false
      t.timestamps
    end
  end
end
