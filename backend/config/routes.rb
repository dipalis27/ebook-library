Rails.application.routes.draw do
  namespace :api do
    resources :ebooks, only: %i[index show create destroy] do
      member do
        get :download
      end

      collection do
        get :search
      end
    end
  end

  get "/up", to: proc { [200, { "Content-Type" => "application/json" }, ['{"status":"ok"}']] }
end
