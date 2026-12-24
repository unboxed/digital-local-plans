# frozen_string_literal: true

DlpAdmin::Engine.routes.draw do
  root "account_requests#index"

  resources :account_requests, path: "account-requests", only: :index do
    patch :approve, on: :member
  end

  resources :organisations, only: :index do
    post :import, on: :collection
  end

  resources :users, only: :index do
    member do
      patch :grant_admin, path: "grant-admin"
      patch :revoke_admin, path: "revoke-admin"
    end
  end
end
