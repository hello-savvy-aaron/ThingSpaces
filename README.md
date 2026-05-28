# [Project Name]

> **Note**: This is a template Rails 8.0 application. Replace `[Project Name]` and project-specific details with your own.

Check out /docs/*

A modern Rails 8.0 application template built with Hotwire, Tailwind CSS, and PostgreSQL.

## Tech Stack

- **Ruby**: 3.2.8
- **Rails**: 8.0 (Hotwire, Turbo, Stimulus)
- **Database**: PostgreSQL with Solid Queue (background jobs) and Solid Cache
- **Frontend**: Tailwind CSS 4.0, Importmap
- **Authentication**: Session-based + OAuth (Google, GitHub)
- **Deployment**: Docker + AWS App Runner + Terraform

## Quick Start - Development

### Prerequisites

- Ruby 3.2.8
- PostgreSQL
- Node.js (for Tailwind CSS)

### Setup

```bash
bin/setup
```

This will:
- Install dependencies (gems and npm packages)
- Create and migrate the database
- Start the development server on port 3000

### Running the App

```bash
bin/dev
```

Visit http://localhost:3000

## Quick Start - Deployment

**One command to deploy to production**:

```bash
./deploy.sh
```

This script handles everything:
- ARM64-only Docker build (no multi-arch manifests)
- ECR authentication and image push
- Terraform deployment with timestamp trigger
- Architecture verification

### Why a Deployment Script?

Multi-architecture Docker manifests can cause AWS App Runner to pull the wrong architecture (AMD64 instead of ARM64), resulting in deployment timeouts. The `deploy.sh` script ensures ARM64-only builds and validates manifests before deployment.

**📖 For detailed deployment documentation, troubleshooting, and emergency procedures, see [docs/deployment.md](docs/deployment.md)**

> **Template Note**: If deploying to different architecture (AMD64/x86), update deploy.sh platform flag accordingly.

### Infrastructure Setup

For initial AWS infrastructure setup (VPC, RDS, ECR, App Runner service):

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

See [terraform/README.md](terraform/README.md) for infrastructure configuration details.

## Development Commands

### Database

```bash
bin/rails db:migrate       # Run migrations
bin/rails db:rollback      # Rollback last migration
bin/rails db:reset         # Drop, create, migrate
bin/rails console          # Rails console
```

### Testing

```bash
bin/rails test                                    # Run all tests
bin/rails test test/models/user_test.rb          # Run specific file
bin/rails test test/models/user_test.rb:10       # Run specific line
```

### Assets

```bash
npm run watch              # Watch and rebuild Tailwind CSS
npm run build              # Build for production
```

### Code Quality

```bash
bin/brakeman              # Security scanner
bundle exec rubocop       # Style checker
```

## Architecture

### Authentication

- Custom session-based authentication with OAuth support (following Rails 8 patterns)
- OAuth providers: Google, GitHub (via OmniAuth)
- Session management via `Current.session` and `Authentication` concern
- Database-backed sessions with user_agent and IP tracking
- See [docs/authentication.md](docs/authentication.md) for detailed authentication flows

### Database Strategy

Rails 8 "Solid Stack" - database-backed services:
- **Solid Queue**: Background jobs (replaces Redis/Sidekiq)
- **Solid Cache**: Application caching (replaces Redis/Memcached)
- PostgreSQL-centric architecture simplifies infrastructure

### Frontend

- **Hotwire**: Turbo Drive for SPA-like navigation, Turbo Frames for partial updates, Turbo Streams for real-time DOM updates
- **Stimulus**: Lightweight JavaScript controllers for interactivity
- **Tailwind CSS 4.0**: Utility-first styling with live reload
- **Daisy UI**: Component library (Scalo template design system)
- **Importmap**: ES modules without bundling or build step

### Deployment

Two deployment options:

1. **AWS (Recommended)**: Docker → ECR → App Runner + RDS via Terraform
   - One-command deployment: `./deploy.sh`
   - ARM64 architecture for optimal performance
   - See [docs/deployment.md](docs/deployment.md)

2. **Kamal**: Docker-based deployment to any server
   - Configuration in `config/deploy.yml`
   - See Kamal documentation

## Project Structure

```
app/
├── controllers/
│   ├── concerns/
│   │   └── authentication.rb      # Auth logic for all controllers
│   ├── sessions/
│   │   └── omni_auths_controller.rb  # OAuth callbacks
│   └── sessions_controller.rb     # Email/password auth
├── models/
│   ├── current.rb                 # Request-scoped attributes
│   ├── session.rb                 # Database-backed sessions
│   ├── user.rb                    # User model with has_secure_password
│   └── omni_auth_identity.rb      # OAuth provider links
├── views/
└── javascript/
    └── controllers/                # Stimulus controllers

config/
├── credentials/                    # Encrypted credentials
├── deploy.yml                      # Kamal configuration
├── database.yml                    # Database config (Solid adapters)
├── queue.yml                       # Solid Queue config
└── cache.yml                       # Solid Cache config

terraform/                          # AWS infrastructure as code
├── main.tf                         # App Runner, RDS, ECR, IAM
├── variables.tf                    # Configuration variables
└── terraform.tfvars.example        # Example configuration

docs/
└── deployment.md                   # Comprehensive deployment guide

deploy.sh                           # Automated deployment script
fix-ecr-manifests.sh                # ECR cleanup for multi-arch issues
```

## Configuration

### OAuth Setup

Add credentials via environment variables (recommended) or Rails credentials:

```bash
# Environment variables
export GOOGLE_CLIENT_ID="your_client_id"
export GOOGLE_CLIENT_SECRET="your_client_secret"
export GITHUB_CLIENT_ID="your_client_id"
export GITHUB_CLIENT_SECRET="your_client_secret"

# OR: Rails credentials
bin/rails credentials:edit
```

### Database Configuration

The app uses database-backed adapters for queue and cache. Configuration is in:
- `config/database.yml` - Database connections
- `config/queue.yml` - Solid Queue settings
- `config/cache.yml` - Solid Cache settings

## Documentation

- **[CLAUDE.md](CLAUDE.md)** - Detailed project guide for AI assistants
- **[docs/deployment.md](docs/deployment.md)** - Comprehensive deployment guide
- **[terraform/README.md](terraform/README.md)** - Infrastructure setup and configuration
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Technical explanation of ARM64 architecture

## License

[Add your license here]
