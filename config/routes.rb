Rails.application.routes.draw do
  # Mount Action Cable for real-time features
  mount ActionCable.server => "/cable"

  # Mount Lookbook in development for component documentation
  mount Lookbook::Engine, at: "/lookbook" if Rails.env.development?

  get "dashboards/index"

  # User links (QR codes)
  get "links", to: "links#index", as: :links

  # Authentication routes
  resource :session
  resource :registration, only: [ :new, :create ]
  resources :passwords, param: :token
  resource :profile, only: [ :edit, :update ]

  # Phone authentication routes
  resource :phone_session, only: [ :new, :create ] do
    get :verify
    post :confirm
  end

  # Notification signups
  resources :notification_signups, only: [ :new, :create ]

  # Beta signups
  resources :beta_signups, only: [ :create ]

  # Static pages
  get "terms", to: "pages#terms", as: :terms
  get "privacy", to: "pages#privacy", as: :privacy
  get "faqs", to: "faqs#index", as: :faqs

  # Marketing landing page
  get "marketing", to: "marketings#index", as: :marketing

  # User link generation
  get "user-link-generator", to: "user_links#index", as: :user_link_generator
  post "user_links/generate", to: "user_links#generate", as: :generate_user_link
  patch "user_links/:id", to: "user_links#update", as: :update_user_link

  # Blog routes (public)
  get "blog", to: "blog#index", as: :blog
  get "blog/:slug", to: "blog#show", as: :blog_post

  # Short URL redirects and QR code view pages (must be before other routes to avoid conflicts)
  get "q/:short_code/view", to: "user_links#show", as: :user_link_view
  get "q/:short_code", to: "redirects#show", as: :short_url

  # Event tracking
  resources :events, only: [ :create ]

  # OAuth routes
  get "/auth/:provider/callback" => "sessions/omni_auths#create", as: :omniauth_callback
  get "/auth/failure" => "sessions/omni_auths#failure", as: :omniauth_failure

  # SEO files
  get "sitemap.xml", to: "sitemaps#index", defaults: { format: :xml }

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Health check endpoints (SRE/monitoring)
  get "health/live" => "health#live", as: :health_live      # Liveness probe
  get "health/ready" => "health#ready", as: :health_ready   # Readiness probe
  get "health" => "health#show", as: :health                # Full health dashboard (HTML)

  # Deployment tracking
  resources :deployments, only: [ :index, :show, :create ]

  # Admin routes
  namespace :admin do
    resources :dashboards, only: [ :index ]
    get "analytics", to: "analytics#index", as: :analytics

    # Blog management
    namespace :blog do
      resources :posts
    end

    # Table management (alphabetized)
    resources :beta_signups, only: [ :index ]
    resources :deployments, only: [ :index ]
    resources :events, only: [ :index ]
    resources :notification_signups, only: [ :index ]
    resources :posts, only: [ :index ]
    resources :user_links, only: [ :index ]
    resources :users, only: [ :index ]
  end

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "homes#index"
end
