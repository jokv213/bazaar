Rails.application.routes.draw do
  # Avo admin — mounted at /admin, restricted to admins.
  authenticate :user, ->(u) { u.has_role?(:admin) } do
    mount_avo
  end

  devise_for :users, controllers: { omniauth_callbacks: "users/omniauth_callbacks" }

  # ── Storefront (public shopping experience) ──────────────────────
  root "storefront/home#index"

  scope module: :storefront do
    resources :products, only: %i[index show], param: :slug do
      resources :reviews, only: %i[create destroy]
    end
    resources :shops,      only: :show, param: :slug
    resources :categories, only: :show, param: :slug
    resource  :cart,       only: :show
    resources :cart_items, only: %i[create update destroy]
    resource  :checkout,   only: %i[show create]
    resources :orders,     only: %i[index show] do
      member { get :invoice }
    end
    resources :favorites,  only: %i[create destroy]
    resources :notifications, only: %i[index] do
      collection { patch :read_all }
      member { patch :read }
    end
  end

  # ── Seller dashboard ─────────────────────────────────────────────
  namespace :seller do
    root "dashboard#index"
    resources :products do
      member do
        patch :publish
        patch :archive
      end
    end
    resources :orders, only: %i[index show] do
      member do
        patch :fulfill
        patch :ship
        patch :deliver
      end
    end
    resources :payouts, only: :index
  end

  # ── JSON API (v1) ────────────────────────────────────────────────
  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      post "auth", to: "authentication#create"
      resources :products, only: %i[index show]
      resources :shops,    only: %i[index show]
      resources :orders,   only: %i[index show]
    end
  end

  # ── Background jobs UI (admins only, guarded in the constraint) ──
  require "sidekiq/web"
  authenticate :user, ->(u) { u.has_role?(:admin) } do
    mount Sidekiq::Web => "/sidekiq"
  end

  # ── Health / PWA ─────────────────────────────────────────────────
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
