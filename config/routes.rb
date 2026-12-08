Rails.application.routes.draw do
  # Resources are addressed by UUID, never by a sequential integer.
  # The constraint makes a malformed id a 404 at the router, before any controller or query runs.
  uuid = /[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}/

  root "home#index"

  resources :categories, except: :show, constraints: { id: uuid }
  resources :receipts, only: %i[new create]

  resources :products, constraints: { id: uuid } do
    resources :stock_movements, only: :create, path: "movements"
  end

  namespace :api do
    namespace :v1 do
      resources :categories, except: %i[new edit], constraints: { id: uuid }
      resources :receipts, only: :create
      resources :products, except: %i[new edit], constraints: { id: uuid } do
        resources :stock_movements, only: %i[index create], path: "movements"
      end
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
