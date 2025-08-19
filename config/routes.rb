Rails.application.routes.draw do
  resources :projects
  resources :brands
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  root "roles#index"

  # Brands (Stanze)
  resources :brands do
    # Projects dentro Brands (max 2 livelli)
    resources :projects, except: [ :show ]
  end

  # Projects standalone per gestione Roles
  resources :projects do
    # Roles dentro Projects (max 2 livelli)
    resources :roles, except: [ :show ]
  end




  resources :roles do
    member do
      get :process_map
    end
     resources :workflows
     resources :workflow_steps
  end


  resources :workflows  do
    resources :workflow_steps
  end

  resources :workflow_steps  do
    resources :steps, except: [ :show ] do
        member do
          post :add_existing
        end
        collection do
          post :reorder
        end
    end
  end


  resources :steps, only: [ :update ] # Per aggiornare posizioni via AJAX
end
