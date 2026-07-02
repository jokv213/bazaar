Rails.application.routes.draw do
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
    resources :orders,     only: %i[index show]
    resources :favorites,  only: %i[create destroy]
  end

  # ── Health / PWA ─────────────────────────────────────────────────
  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
