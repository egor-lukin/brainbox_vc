Rails.application.routes.draw do
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  resource :session
  resources :passwords, param: :token

  resource :profile, only: [ :show ], controller: :users
  resource :mentor, only: [ :show, :create ]
  resources :startup_requests, only: [ :new, :create, :edit, :update ]
  resources :startups, only: [ :create, :show ]
  resources :mentor_requests, only: [ :new, :create ]

  namespace :auth do
    resources :magic_links, only: [ :new, :create, :show ], param: :token
  end

  namespace :partner do
    resources :startups, only: [ :index, :show ] do
      resources :monthly_updates, only: [ :index, :new, :create ]
    end
  end

  namespace :mentor do
    resource :dashboard, only: [ :show ]
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root to: "sessions#new"
end
