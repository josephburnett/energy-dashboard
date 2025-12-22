Rails.application.routes.draw do
  # Authentication
  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # Dashboard (root)
  root "dashboards#net_zero"

  # Dashboard views
  get "/dashboard/net_zero", to: "dashboards#net_zero", as: :net_zero_dashboard
  get "/dashboard/usage_intensity", to: "dashboards#usage_intensity", as: :usage_intensity_dashboard

  # Resources
  resources :accounts do
    resources :meters, shallow: true
  end

  resources :consumers

  resources :meters, only: [] do
    resources :readings, shallow: true
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
