# [ГЕНЕРОВАНО] каркас файлу (rails new); [ВЛАСНЕ] — усі маршрути застосунку
Rails.application.routes.draw do
  root "home#index"

  # Каталог і картка товару (+ відгуки, вкладені ресурси)
  resources :products, only: %i[index show] do
    resources :reviews, only: :create
  end

  # Кошик
  resource :cart, only: :show
  resources :cart_items, only: %i[create update destroy]

  # Замовлення (+ оплата карткою, вкладений ресурс), список бажань
  resources :orders, only: %i[index show new create] do
    resource :payment, only: %i[new create]
  end
  resources :wishlist_items, only: %i[index create destroy]

  # Зворотний зв'язок
  resources :contact_messages, only: %i[index new create]
  get "contacts", to: "contact_messages#new", as: :contacts

  # Реєстрація та автентифікація
  resources :users, only: %i[new create]
  get    "register", to: "users#new",       as: :register
  get    "login",    to: "sessions#new",    as: :login
  post   "login",    to: "sessions#create"
  delete "logout",   to: "sessions#destroy", as: :logout

  # Адміністративна панель (менеджер / адміністратор)
  namespace :admin do
    root "dashboard#index"
    resources :products, except: :show
    resources :categories, except: :show
    resources :orders, only: %i[index show update]
    resources :users, only: %i[index update]
    resources :reviews, only: %i[index update destroy]
    resources :contact_messages, only: %i[index show update]
    resource  :report, only: :show
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
