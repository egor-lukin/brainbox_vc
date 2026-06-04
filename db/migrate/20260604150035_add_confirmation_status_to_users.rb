class AddConfirmationStatusToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :confirmation_status, :string, default: "not_approved", null: false
  end
end
