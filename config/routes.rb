Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :pix, only: [:create]
    end
  end
end