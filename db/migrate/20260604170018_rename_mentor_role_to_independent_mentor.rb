class RenameMentorRoleToIndependentMentor < ActiveRecord::Migration[8.1]
  def up
    User.where(role: "mentor").update_all(role: "independent_mentor")
  end

  def down
    User.where(role: "independent_mentor").update_all(role: "mentor")
  end
end
