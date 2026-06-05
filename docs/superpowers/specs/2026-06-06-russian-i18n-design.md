# Russian i18n for all views

**Date:** 2026-06-06  
**Branch:** feat/add-russian-translation

## Goal

Replace all hardcoded user-facing strings in views with `t()` calls and move every string into `ru.yml`. This covers both English strings (not yet translated) and Russian strings that are currently hardcoded inline.

## Context

- `config.i18n.default_locale = :ru` is already set in `config/application.rb`
- `ru.yml` already contains translations for `startup_requests` form, `startups`, `users`, `enums`, and `activerecord` errors — these are untouched
- `en.yml` stays minimal (no English translations added)

## Approach

Russian-only locale file. All user-facing text in every view and layout is extracted to `ru.yml` using the Rails path convention (`controller.action.key`). Views use `t(".key")` (auto-scoped to current template). No controller, route, or model changes.

## Locale key structure

New keys added to `ru.yml` (existing keys unchanged):

```yaml
ru:
  layouts:
    admin:
      nav:
        dashboard: "Дашборд"
        requests: "Заявки"
        chats: "Чаты"
        logout: "Выйти"
        back: "← Назад"
    mentor:
      nav:
        dashboard: "Дашборд"
        requests: "Заявки"
        mentors: "Менторы"
        logout: "Выйти"
        back: "← Назад"
    partner:
      nav:
        dashboard: "Дашборд"
        startups: "Стартапы"
        requests: "Заявки"
        mentors: "Менторы"
        logout: "Выйти"
        back: "← Назад"

  admin:
    chats:
      index:
        title: "AI Чаты"
        messages: "сообщений"
        cost: "Стоимость"
      show:
        agent: "Агент"
        created: "Создан"
        total_cost: "Общая стоимость"
        messages: "Сообщений"
        tokens_in: "Вх"
        tokens_out: "Исх"
    dashboards:
      show:
        title: "Дашборд"
        token_spent: "Потрачено токенов"
        new_requests: "Новые заявки"
    startup_requests:
      index:
        title: "Заявки стартапов"
      show:
        goal: "Цель"
        main_question: "Главный вопрос"
        assessment: "Оценка"
        team: "Команда"
        mrr: "MRR"
        clients: "Клиенты"
        round: "Раунд"

  auth:
    magic_links:
      new:
        title: "Войти по магической ссылке"
        subtitle: "Мы отправим вам ссылку для мгновенного входа — без пароля."
        email: "Email"
        submit: "Отправить ссылку"

  sessions:
    new:
      title: "Войти"
      subtitle: "Введите данные для доступа к аккаунту."
      email: "Email"
      password: "Пароль"
      submit: "Войти"
      forgot_password: "Забыли пароль?"

  home:
    show:
      badge: "Принимаем заявки от стартапов"
      tagline: "Венчурный фонд, который инвестирует в людей — и подбирает ментора под каждый стартап индивидуально."
      apply: "Подать заявку →"
      become_mentor: "Стать ментором"

  mentor:
    dashboards:
      show:
        eyebrow: "Ментор"
        title: "Кабинет ментора"
        welcome: "Добро пожаловать в кабинет ментора. Здесь будут появляться подходящие стартапы."
    mentor_cards:
      edit:
        title: "Профиль ментора"
        subtitle: "Заполните все поля, чтобы начать получать заявки от стартапов."
        about_you: "О вас"
        full_name: "Имя и Фамилия"
        age: "Сколько вам лет?"
        city: "В каком городе вы находитесь?"
        professional_experience: "Профессиональный опыт"
        current_role: "Чем вы занимаетесь сейчас? (должность и компания, до 25 знаков)"
        strengths: "Ваши сильные стороны и ключевые компетенции (до 90 знаков)"
        achievements: "Какими достижениями вы гордитесь?"
        entrepreneurship_years: "Сколько лет вашему опыту предпринимательства?"
        top_industries: "В каких отраслях у вас наибольший опыт? (до 90 знаков)"
        mentoring_experience: "Опыт менторства"
        has_mentoring_experience: "Был ли у вас опыт менторства?"
        yes: "Да"
        no: "Нет"
        mentoring_experience_details: "Расскажите подробнее об опыте менторства"
        startup_preferences: "Предпочтения по стартапам"
        preferred_stages: "Стартапы на какой стадии вам наиболее интересны?"
        preferred_startup_industries: "Стартапы в какой отрасли вам интересно консультировать?"
        help_topics: "В каких темах интересно помогать фаундеру?"
        commitments: "Готовность к участию"
        available_2h_monthly: "Готовы зарезервировать 2 часа в месяц для созвонов?"
        open_to_board: "Готовы дистанционно участвовать в Совете директоров?"
        willing_to_invest: "Готовы инвестировать собственные средства в капитал фонда?"
        investment_details: "Расскажите подробнее"
        interested_in_equity: "Интересно ли увеличивать собственную долю в стартапе?"
        superpower: "В чём сила?"
        save: "Сохранить профиль"
    mentors:
      index:
        eyebrow: "Сеть"
        title: "Менторы"
      show:
        eyebrow: "Ментор"
        back: "← Все менторы"
        expertise: "Экспертиза"
        recommended_by: "Рекомендован"
    requests:
      index:
        title: "Заявки"

  mentors:
    show:
      title: "Стать ментором"
      subtitle: "Поделитесь экспертизой с новым поколением фаундеров."
      first_name: "Имя"
      last_name: "Фамилия"
      email: "Email"
      submit: "Зарегистрироваться как ментор"

  partner:
    dashboards:
      show:
        eyebrow: "Кабинет партнёра"
        title: "Добро пожаловать"
    mentors:
      index:
        eyebrow: "Сеть"
        title: "Менторы"
      show:
        eyebrow: "Ментор"
        back: "← Все менторы"
        expertise: "Экспертиза"
        recommended_by: "Рекомендован"
    monthly_updates:
      index:
        eyebrow: "Ежемесячные отчёты"
        add_update: "Добавить отчёт"
        no_updates: "Отчётов пока нет."
      new:
        title: "Новый ежемесячный отчёт"
        back: "Назад"
        upload_label: "Загрузить транскрипт (.txt, макс. 5МБ)"
        upload: "Загрузить"
      show:
        eyebrow: "Ежемесячные отчёты"
        full_transcript: "Полный транскрипт"
    requests:
      index:
        title: "Заявки"
    startups:
      index:
        eyebrow: "Портфель"
        title: "Стартапы"
      show:
        eyebrow: "Стартап"
        view_updates: "Ежемесячные отчёты →"
        goal: "Цель"
        main_question: "Главный вопрос"
        assessment: "Оценка"
        mrr: "MRR"
        clients: "Клиенты"
        round: "Раунд"
    transcripts:
      show:
        title: "Транскрипт"
```

## Files changed

### `config/locales/ru.yml`
All new keys appended above existing content.

### Layouts
- `app/views/layouts/admin.html.erb` — nav links, back link, title
- `app/views/layouts/mentor.html.erb` — nav links, back link, title
- `app/views/layouts/partner.html.erb` — nav links, back link, title

### Admin views
- `app/views/admin/chats/index.html.erb`
- `app/views/admin/chats/show.html.erb`
- `app/views/admin/dashboards/show.html.erb`
- `app/views/admin/startup_requests/index.html.erb`
- `app/views/admin/startup_requests/show.html.erb`

### Auth / Sessions
- `app/views/auth/magic_links/new.html.erb`
- `app/views/sessions/new.html.erb`

### Home
- `app/views/home/show.html.erb`

### Mentor views
- `app/views/mentor/dashboards/show.html.erb`
- `app/views/mentor/mentor_cards/edit.html.erb`
- `app/views/mentor/mentors/index.html.erb`
- `app/views/mentor/mentors/show.html.erb`
- `app/views/mentor/requests/index.html.erb`
- `app/views/mentors/show.html.erb`

### Partner views
- `app/views/partner/dashboards/show.html.erb`
- `app/views/partner/mentors/index.html.erb`
- `app/views/partner/mentors/show.html.erb`
- `app/views/partner/monthly_updates/index.html.erb`
- `app/views/partner/monthly_updates/new.html.erb`
- `app/views/partner/monthly_updates/show.html.erb`
- `app/views/partner/requests/index.html.erb`
- `app/views/partner/startups/index.html.erb`
- `app/views/partner/startups/show.html.erb`
- `app/views/partner/transcripts/show.html.erb`

### Partials (read before implementation to check for hardcoded strings)
- `app/views/mentor/mentors/_mentor.html.erb`
- `app/views/mentor/mentor_suggestions/_mentor_suggestion.html.erb`
- `app/views/partner/mentors/_mentor.html.erb`
- `app/views/partner/mentor_suggestions/_mentor_suggestion.html.erb`
- `app/views/partner/monthly_updates/_monthly_update.html.erb`
- `app/views/partner/monthly_updates/_short_monthly_update.html.erb`
- `app/views/partner/startups/_startup.html.erb`

## Out of scope

- Mailer views (separate concern, separate locale keys needed)
- `passwords/` views (not part of this branch's scope)
- `startup_requests/_form.html.erb` (already uses `t()` calls throughout)
- PWA manifest/service worker
- `en.yml` (stays minimal)
- No controller, model, or route changes
