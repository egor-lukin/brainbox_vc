User.find_or_create_by!(email_address: "admin@test.com") do |u|
  u.password = "12345678"
end

[
  {
    email_address: "mentor1@test.com",
    first_name: "Alice",
    last_name: "Chen",
    current_position: "Partner at Example Ventures",
    participation_format: "time_on_equity",
    expertise: "SaaS scaling and go-to-market strategy",
    recommended_by: "John Doe"
  },
  {
    email_address: "mentor2@test.com",
    first_name: "Bob",
    last_name: "Smith",
    current_position: "CTO at FinCo",
    participation_format: "time_and_money",
    expertise: "Fintech infrastructure and API design",
    recommended_by: "Jane Doe"
  },
  {
    email_address: "mentor3@test.com",
    first_name: "Carol",
    last_name: "Johnson",
    current_position: "COO at Marketplace Inc",
    participation_format: "resources_on_equity",
    expertise: "Marketplace dynamics and operations",
    recommended_by: nil
  }
].each do |attrs|
  mentor = User.find_or_create_by!(email_address: attrs[:email_address]) do |u|
    u.password = "12345678"
    u.role = :mentor
    u.first_name = attrs[:first_name]
    u.last_name = attrs[:last_name]
  end

  MentorCard.find_or_create_by!(mentor: mentor) do |card|
    card.current_position = attrs[:current_position]
    card.participation_format = attrs[:participation_format]
    card.expertise = attrs[:expertise]
    card.recommended_by = attrs[:recommended_by]
  end
end
