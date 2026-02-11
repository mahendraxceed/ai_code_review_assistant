Rails.application.routes.draw do
  resources :code_reviews, only: [ :index, :show, :new, :create ] do
    member do
      post :retry
    end
    resources :messages, only: [ :create ], controller: "code_review_messages"
  end

  root "code_reviews#index"

  get "up" => "rails/health#show", as: :rails_health_check
end

