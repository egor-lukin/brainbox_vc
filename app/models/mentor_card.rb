class MentorCard < ApplicationRecord
  belongs_to :mentor, class_name: "User"

  enum :participation_format, {
    time_on_equity: "time_on_equity",
    resources_on_equity: "resources_on_equity",
    time_and_money: "time_and_money",
    unknown: "unknown"
  }
end
