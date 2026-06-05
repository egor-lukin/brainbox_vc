User.find_or_create_by!(email_address: "admin@test.com") do |u|
  u.password = "12345678"
end

[
  {
    role: :independent_mentor,
    email_address: "mentor1@test.com",
    first_name: "Alice",
    last_name: "Chen",
    current_position: "Partner at Example Ventures",
    participation_format: "time_on_equity",
    expertise: "SaaS scaling and go-to-market strategy",
    recommended_by: "John Doe"
  },
  {
    role: :independent_mentor,
    email_address: "mentor2@test.com",
    first_name: "Bob",
    last_name: "Smith",
    current_position: "CTO at FinCo",
    participation_format: "time_and_money",
    expertise: "Fintech infrastructure and API design",
    recommended_by: "Jane Doe"
  },
  {
    role: :partner_mentor,
    email_address: "mentor3@test.com",
    first_name: "Carol",
    last_name: "Johnson",
    current_position: "COO at Marketplace Inc",
    participation_format: "resources_on_equity",
    expertise: "Marketplace dynamics and operations",
    recommended_by: nil,
    mentored_startups: [
      {
        founder_email: "founder1@test.com",
        founder_first_name: "David",
        founder_last_name: "Park",
        name: "ShopFlow",
        description: "B2B marketplace for retail supply chain",
        industry: :marketplace,
        stage: :seed,
        site: "https://shopflow.io",
        request_data: {
          team_users: "3",
          round: "$500K",
          assessment: "Strong product-market fit in retail vertical",
          goal: "Expand to 50 enterprise clients",
          mrr: "$12000",
          clients_count: "8",
          main_question: "How to accelerate enterprise sales cycle?"
        }
      },
      {
        founder_email: "founder2@test.com",
        founder_first_name: "Maria",
        founder_last_name: "Santos",
        name: "EduBridge",
        description: "Online platform connecting tutors with students",
        industry: :edtech,
        stage: :pre_seed,
        site: "https://edubridge.co",
        request_data: {
          team_users: "2",
          round: "$200K",
          assessment: "Early traction with 500 active users",
          goal: "Reach 5000 users in 6 months",
          mrr: "$3000",
          clients_count: "150",
          main_question: "Best strategy for tutor acquisition?"
        }
      }
    ]
  }
].each do |attrs|
  mentor = User.find_or_create_by!(email_address: attrs[:email_address]) do |u|
    u.password = "12345678"
    u.first_name = attrs[:first_name]
    u.last_name = attrs[:last_name]
    u.role = attrs[:role]
  end

  MentorCard.find_or_create_by!(mentor: mentor) do |card|
    card.current_position = attrs[:current_position]
    card.participation_format = attrs[:participation_format]
    card.expertise = attrs[:expertise]
    card.recommended_by = attrs[:recommended_by]
  end

  Array(attrs[:mentored_startups]).each do |startup_attrs|
    founder = User.find_or_create_by!(email_address: startup_attrs[:founder_email]) do |u|
      u.password = "12345678"
      u.first_name = startup_attrs[:founder_first_name]
      u.last_name = startup_attrs[:founder_last_name]
    end

    startup_request = StartupRequest.find_or_create_by!(name: startup_attrs[:name]) do |sr|
      sr.description = startup_attrs[:description]
      sr.industry = startup_attrs[:industry]
      sr.stage = startup_attrs[:stage]
      sr.site = startup_attrs[:site]
      sr.request_data = startup_attrs[:request_data]
      sr.status = :sent
    end

    Startup.find_or_create_by!(startup_request: startup_request) do |s|
      s.user = founder
      s.mentor = mentor
      s.name = startup_attrs[:name]
      s.description = startup_attrs[:description]
      s.industry = startup_attrs[:industry]
      s.stage = startup_attrs[:stage]
      s.site = startup_attrs[:site]
      s.request_data = startup_attrs[:request_data]
      s.tracking_status = :mentor_assigned
    end
  end
end
