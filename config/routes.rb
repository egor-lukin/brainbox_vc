Rails.application.routes.draw do
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  resource :session, only: [ :destroy ]
  get "login" => "auth/magic_links#new"

  root to: "home#show"
  resource :mentor, only: [ :show, :create ]
  resources :startup_requests, only: [ :new, :create ]

  namespace :auth do
    resources :magic_links, only: [ :new, :create, :show ], param: :token
  end

  namespace :partner do
    resource :dashboard, only: [ :show ]
    resources :requests, only: [ :index ]
    resources :mentors, only: [ :index, :show ]

    resources :startups, only: [ :index, :show ] do
      resources :monthly_updates, only: [ :index, :new, :create, :show ] do
        resource :transcripts, only: [ :show ]
      end
    end
  end

  namespace :mentor do
    resource :dashboard, only: [ :show ]
    resource :mentor_card, only: [ :edit, :update ]
    resources :requests, only: [ :index ]
    resources :mentors, only: [ :index, :show ]
  end

  namespace :admin do
    resource :dashboard, only: [ :show ]
    resources :startup_requests, only: [ :index, :show ]
    resources :chats, only: [ :index, :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
