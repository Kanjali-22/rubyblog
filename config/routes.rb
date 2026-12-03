Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  get "signup", to: "registrations#new", as: :signup
  post "signup", to: "registrations#create"

  namespace :admin do
    get "dashboard", to: "dashboard#show", as: :dashboard
    resources :categories, only: %i[index new create edit update destroy], param: :slug
    resources :comments, only: %i[index destroy] do
      member do
        patch :approve
        patch :reject
      end
    end
  end

  resources :categories, only: %i[index show], param: :slug

  get "home/index"
  get "up" => "rails/health#show", as: :rails_health_check
  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact
  root "home#index"
  resources :posts, param: :slug do
    resources :comments, only: :create
  end
end