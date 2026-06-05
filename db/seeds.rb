User.find_or_create_by!(email_address: "admin@test.com") do |u|
  u.password = "12345678"
  u.role = "admin"
end

[
  {
    role: :independent_mentor,
    email_address: "mentor1@test.com",
    first_name: "Алина",
    last_name: "Чен",
    current_position: "Партнёр в Example Ventures",
    participation_format: "time_on_equity",
    expertise: "Масштабирование SaaS и стратегия выхода на рынок",
    recommended_by: "Иван Иванов"
  },
  {
    role: :independent_mentor,
    email_address: "mentor2@test.com",
    first_name: "Борис",
    last_name: "Смит",
    current_position: "Технический директор в FinCo",
    participation_format: "time_and_money",
    expertise: "Финтех-инфраструктура и проектирование API",
    recommended_by: "Мария Петрова"
  },
  {
    role: :partner_mentor,
    email_address: "mentor3@test.com",
    first_name: "Виктор",
    last_name: "Джонсон",
    current_position: "Операционный директор в Marketplace Inc",
    participation_format: "resources_on_equity",
    expertise: "Динамика маркетплейсов и операционное управление",
    recommended_by: nil,
    mentored_startups: [
      {
        founder_email: "founder1@test.com",
        founder_first_name: "Дмитрий",
        founder_last_name: "Парков",
        name: "ShopFlow",
        description: "B2B маркетплейс для розничной цепочки поставок",
        industry: :marketplace,
        stage: :seed,
        site: "https://shopflow.io",
        request_data: {
          team_users: "3",
          round: "$500K",
          assessment: "Хорошее соответствие продукта рынку в ритейл-вертикали",
          goal: "Расширить до 50 корпоративных клиентов",
          mrr: "$12000",
          clients_count: "8",
          main_question: "Как ускорить цикл корпоративных продаж?"
        }
      },
      {
        founder_email: "founder2@test.com",
        founder_first_name: "Мария",
        founder_last_name: "Соколова",
        name: "EduBridge",
        description: "Онлайн-платформа для связи репетиторов с учениками",
        industry: :edtech,
        stage: :pre_seed,
        site: "https://edubridge.co",
        request_data: {
          team_users: "2",
          round: "$200K",
          assessment: "Ранняя тракция с 500 активными пользователями",
          goal: "Достичь 5000 пользователей за 6 месяцев",
          mrr: "$3000",
          clients_count: "150",
          main_question: "Лучшая стратегия привлечения репетиторов?"
        }
      }
    ]
  },
  {
    role: :partner_mentor,
    email_address: "mentor4@test.com",
    first_name: "Иван",
    last_name: "Семенов",
    current_position: "Операционный директор в Ozon",
    participation_format: "resources_on_equity",
    expertise: "Динамика маркетплейсов и операционное управление",
    recommended_by: nil,
    mentored_startups: [
      {
        founder_email: "founder5@test.com",
        founder_first_name: "Мария",
        founder_last_name: "Васильева",
        name: "Samolet",
        description: "Онлайн-платформа для связи репетиторов с учениками",
        industry: :edtech,
        stage: :pre_seed,
        site: "https://edubridge.co",
        request_data: {
          team_users: "2",
          round: "$200K",
          assessment: "Ранняя тракция с 500 активными пользователями",
          goal: "Достичь 5000 пользователей за 6 месяцев",
          mrr: "$3000",
          clients_count: "150",
          main_question: "Лучшая стратегия привлечения репетиторов?"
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
