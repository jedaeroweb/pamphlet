Rails.application.routes.draw do
  # For details on the DSL available within this file, see http://guides.rubyonrails.org/routing.html
  root 'home#index'
  get 'home/demo', to: 'home#demo'
  get '/privacy', to: 'home#privacy'
  get 'feed',:to=>'home#feed'
  get 'sitemap.xml', to: 'sitemap#index', defaults: { format: 'xml' }, as: :sitemap

  # 관리자도 users 테이블의 회원(admin=true)이다. 로그인은 user 로 하고
  # /admins/login 은 관리자용 로그인 화면만 따로 보여준다 (signature_movement 와 같은 방식)
  get    'admins/login',  to: 'admins/sessions#new',     as: :new_admin_session
  post   'admins/login',  to: 'admins/sessions#create',  as: :admin_session
  delete 'admins/logout', to: 'admins/sessions#destroy', as: :destroy_admin_session

  get   'admins/edit', to: 'admins/registrations#edit', as: :edit_admin_registration
  match 'admins',      to: 'admins/registrations#update', via: [:patch, :put], as: :admin_registration

  get   'admins/password/new',  to: 'admins/passwords#new',    as: :new_admin_password
  post  'admins/password',      to: 'admins/passwords#create', as: :admin_password
  get   'admins/password/edit', to: 'admins/passwords#edit',   as: :edit_admin_password
  match 'admins/password',      to: 'admins/passwords#update', via: [:patch, :put], as: nil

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

  get    'users/login',  to: 'users/sessions#new',     as: :new_user_session
  post   'users/login',  to: 'users/sessions#create',  as: :user_session
  delete 'users/logout', to: 'users/sessions#destroy', as: :destroy_user_session
  get    'login',  to: 'users/sessions#new',     as: :login_redirect
  delete 'logout', to: 'users/sessions#destroy', as: :logout_redirect

  get    'users/new',  to: 'users/registrations#new',    as: :new_user_registration
  post   'users',      to: 'users/registrations#create', as: :user_registration
  get    'users/edit', to: 'users/registrations#edit',   as: :edit_user_registration
  match  'users',      to: 'users/registrations#update', via: [:patch, :put], as: nil
  delete 'users',      to: 'users/registrations#destroy', as: nil

  get   'users/password/new',  to: 'users/passwords#new',    as: :new_user_password
  post  'users/password',      to: 'users/passwords#create', as: :user_password
  get   'users/password/edit', to: 'users/passwords#edit',   as: :edit_user_password
  match 'users/password',      to: 'users/passwords#update', via: [:patch, :put], as: nil

  resources :intro, :locations, only: [:index]
  resources :galleries, :blogs, :notices, :histories, :contacts

end
