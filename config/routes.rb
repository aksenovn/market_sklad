Rails.application.routes.draw do
  resource :cart, only: :show
  resources :orders, only: [ :index, :new, :create, :show ]
    namespace :staff do
    resources :orders, only: [ :index, :show ] do
      member do
        patch :complete
        patch :cancel
      end
    end
  end
  resources :cart_items, only: [ :create, :update, :destroy ]
  resources :suppliers

  resources :supplies, only: %i[ index show new create ] do
    post :receive, on: :member
    resources :supply_items, only: :create
  end
  resources :stocks
  resources :warehouses
  get "registration", to: "registrations#new", as: :new_registration
  post "registration", to: "registrations#create"
  resource :session, only: [ :new, :create, :destroy ]
  resources :products
  resources :brands
  resources :categories
  root "home#index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
