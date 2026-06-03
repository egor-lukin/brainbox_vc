class CreateStartups < ActiveRecord::Migration[8.1]
  def change
    create_table :startups do |t|
      t.references :user, null: false, foreign_key: true
      t.references :startup_request, null: false, foreign_key: true
      t.string :name
      t.string :site
      t.string :description
      t.string :industry
      t.string :stage
      t.json :request_data
      t.string :tracking_status, default: "created", null: false
      t.timestamps
    end
  end
end
