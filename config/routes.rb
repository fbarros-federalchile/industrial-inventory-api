Rails.application.routes.draw do
  resources :users

  devise_for :users, 
             skip: [:registrations],
             controllers: {
               sessions: 'auth'
             },
             path: 'auth',
             path_names: {
               sign_in: 'login',
               sign_out: 'logout'
             }

  get "up" => "rails/health#show", as: :rails_health_check

  resources :inventory, only: [] do
    collection do
      post :entry
      post :exit
      post :transfer
      get :movements
    end
  end

  resources :warehouses do
    member do
      post :assign_manager
      post :assign_operator
      get :stock
    end
  end

  resources :products
end
