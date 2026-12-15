Rails.application.routes.draw do
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  root 'home#index'
  get 'home/demo', to: 'home#demo'
  get '/privacy', to: 'home#privacy'
  get 'feed',:to=>'home#feed'
  get 'sitemap.xml', to: 'sitemap#index', defaults: { format: 'xml' }, as: :sitemap

  # 관리자도 users 테이블의 회원(admin=true)이다. 로그인은 user 로 하고
  # /admins/login 은 관리자용 로그인 화면만 따로 보여준다 (signature_movement 와 같은 방식)
  devise_for :admins,
             class_name: 'User',
             skip: [:sessions, :registrations, :passwords]

  devise_scope :admin do
    # ---- Sessions ----
    get    'admins/login',  to: 'admins/sessions#new',     as: :new_admin_session
    post   'admins/login',  to: 'admins/sessions#create',  as: :admin_session
    delete 'admins/logout', to: 'admins/sessions#destroy', as: :destroy_admin_session

    # ---- Registrations ----
    get    'admins/sign_up', to: 'admins/registrations#new',    as: :new_admin_registration
    post   'admins',         to: 'admins/registrations#create', as: :admin_registration
    get    'admins/edit',    to: 'admins/registrations#edit',   as: :edit_admin_registration
    patch  'admins',         to: 'admins/registrations#update'
    put    'admins',         to: 'admins/registrations#update'
    delete 'admins',         to: 'admins/registrations#destroy'

    # ---- Passwords ----
    get   'admins/password/new',  to: 'admins/passwords#new',    as: :new_admin_password
    post  'admins/password',      to: 'admins/passwords#create', as: :admin_password
    get   'admins/password/edit', to: 'admins/passwords#edit',   as: :edit_admin_password
    patch 'admins/password',      to: 'admins/passwords#update'
    put   'admins/password',      to: 'admins/passwords#update'
  end

  namespace :admin do
    root to: 'home#index'

    resources :contacts
    resources :users
    resources :blogs do
      patch :toggle_enable, on: :member
    end
    resources :notices do
      patch :toggle_enable, on: :member
    end
    resources :histories do
      patch :toggle_enable, on: :member
    end
    resources :galleries do
      patch :toggle_enable, on: :member
    end
  end

  devise_for :users, :controllers => { :sessions => "users/sessions",:registrations => "users/registrations" }, :path_names =>  {:sign_up=>'new',:sign_in => 'login', :sign_out => 'logout'}

  devise_scope :user do
    get '/login', to: 'users/sessions#new', as: :login_redirect
    delete '/logout', to: 'users/sessions#destroy', as: :logout_redirect
  end

  resources :intro, :galleries, :blogs, :notices, :locations, :histories, :contacts

end
