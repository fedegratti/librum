Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resource :registration, only: :create
      resources :books, only: %i[index create update destroy] do
        collection do
          get :search
        end
      end
      resources :borrowings, only: %i[index create] do
        member do
          patch :return
        end
      end
      resource :dashboard, only: :show, controller: "dashboard"
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
