class CreateMonthlyUpdates < ActiveRecord::Migration[8.1]
  def change
    create_table :monthly_updates do |t|
      t.references :startup, null: false, foreign_key: true
      t.string :status, null: false, default: "created"
      t.text :raw_transcript_text
      t.text :ai_raw_response
      t.text :ai_summary
      t.json :ai_risks
      t.json :ai_requests
      t.json :ai_hypothesys
      t.json :ai_next_steps

      t.timestamps
    end
  end
end
