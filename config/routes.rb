Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  resource :profile, only: [ :show ], controller: :users
  resources :startup_requests, only: [ :new, :create, :edit, :update ]
  resources :startups, only: [ :create, :show ]
  resources :mentor_requests, only: [ :new, :create ]

  namespace :mentor do
    resources :startups, only: [ :index, :show ] do
      resources :monthly_updates, only: [ :index, :new, :create ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check

  root to: "sessions#new"
end
