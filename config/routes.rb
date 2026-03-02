Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  devise_for :users, skip: :all

  # Provide the user_confirmation route helper that Devise's mailer expects
  devise_scope :user do
    get "/api/v1/auth/confirm", to: "api/v1/auth/confirmations#show", as: :user_confirmation
  end

  namespace :api do
    namespace :v1 do
      namespace :auth do
        post :register, to: "registrations#create"
        post :login, to: "sessions#create"
        delete :logout, to: "sessions#destroy"
        delete :logout_all, to: "sessions#destroy_all"
        post :refresh, to: "tokens#create"
        post :google, to: "google#create"
        post "password/forgot", to: "passwords#forgot"
        patch "password/reset", to: "passwords#reset"
        get :confirm, to: "confirmations#show"
        post "confirm/resend", to: "confirmations#resend"
      end

      resource :profile, only: %i[show update], controller: :profiles do
        patch :avatar
        patch :password
        post "google/connect", to: "profiles#google_connect"
        delete "google/disconnect", to: "profiles#google_disconnect"
      end

      resources :boards do
        post :join, on: :collection
        post :regenerate_invite_code, on: :member
        resource :favorite, controller: :board_favorites, only: %i[create destroy]
        resources :members, controller: :board_members, only: %i[index update destroy]
        resources :columns, only: %i[index create]
        resources :labels, only: %i[index create]
      end

      resources :columns, only: %i[update destroy] do
        patch :reorder, on: :collection
        resources :cards, only: %i[index create]
      end

      resources :cards, only: %i[show update destroy] do
        patch :move, on: :member
        resources :card_labels, only: %i[create], path: :labels
        resources :comments, only: %i[index create]
        resources :activities, only: %i[index]
      end

      resources :card_labels, only: %i[destroy]
      resources :labels, only: %i[update destroy]
      resources :comments, only: %i[update destroy]

      resources :notifications, only: %i[index] do
        patch :read, on: :member
        patch :read_all, on: :collection
      end
    end
  end

  mount ActionCable.server => "/cable"
end
