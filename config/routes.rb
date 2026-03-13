require "sidekiq/web"
Rails.application.routes.draw do

  devise_for :users, controllers: { invitations: 'users/invitations', registrations: "users/registrations", }
  resources :users, only: [:show] do
    collection do
      get :profile
    end
  end
  resources :organizations do
    resources :projects do
      resources :tasks do
        member do
          patch :move
        end
        resources :comments, only: [:create, :update, :destroy, :edit]
        resources :work_logs, only: [:new, :create, :edit, :update, :destroy]
      end
    end
  end
  resource :dashboard, only: [:show]
  root "dashboards#show"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  mount Sidekiq::Web => "/sidekiq"

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  # Defines the root path route ("/")
end
