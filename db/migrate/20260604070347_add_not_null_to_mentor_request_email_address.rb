class AddNotNullToMentorRequestEmailAddress < ActiveRecord::Migration[8.1]
  def change
    change_column_null :mentor_requests, :email_address, false
  end
end
