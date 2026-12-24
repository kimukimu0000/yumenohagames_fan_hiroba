# URLとコントローラーの対応表。admin内は管理者用、posts内は投稿に紐づく画像・保存・コメントの入口。
Rails.application.routes.draw do
  resources :games, only: %i[index show], param: :slug do
    get :cover, on: :member
  end

  resource :session
  resource :guest_session, only: :create
  resources :passwords, param: :token
 root "homes#top"
 get "about", to: "homes#about"

   # 管理者向けURLを/admin以下にまとめ、Admin名前空間のコントローラーへ割り当てる。
   namespace :admin do
    root to: redirect("/admin/login", status: 302)
    get "login", to: "sessions#new", as: :login
     post "login", to: "sessions#create"
      delete "logout", to: "sessions#destroy", as: :logout
        resources :users, only: :index
    resources :users, only: %i[index show update] do
      patch :reactivate, on: :member
    end
            resources :comments, only: %i[index destroy]
                  resources :groups, only: %i[index destroy]
    resources :games, only: %i[index new create destroy]
    resources :posts, only: %i[index destroy]
   end

      resources :groups, only: %i[index create show] do
    resources :group_members, only: %i[create update]
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  get "signup", to: "users#new", as: :signup
resources :users, only: [ :index, :create, :show ]

get "saved-posts", to: "posts#saved", as: :saved_posts

# 投稿を親にした画像表示・保存・コメントのURLも、このブロック内で定義する。
resources :posts do
  get :image, on: :member
  resource :bookmark, only: %i[create destroy]
  resources :comments, only: %i[create destroy]
end

get "mypage", to: "users#mypage", as: :mypage

get "mypage/edit", to: "users#edit", as: :edit_mypage

patch "mypage", to: "users#update"

delete "mypage", to: "users#destroy"
end
