# Architecture Overview

This Rails 8 application follows modern conventions with a focus on simplicity, maintainability, and developer productivity.

## Technology Stack

- **Ruby**: 3.2.8
- **Rails**: 8.0 (latest stable)
- **Database**: PostgreSQL 15+
- **Frontend**: Hotwire (Turbo + Stimulus)
- **Styling**: Tailwind CSS 4.0 + Daisy UI
- **Authentication**: Custom session-based + OAuth
- **Background Jobs**: Solid Queue (database-backed)
- **Caching**: Solid Cache (database-backed)
- **Deployment**: Kamal (Docker) + Terraform (AWS)

## Architecture Decisions

### Solid Stack (Database-Backed Services)

Rails 8 uses database-backed adapters instead of separate infrastructure:

- **Solid Queue** replaces Redis/Sidekiq for background jobs
- **Solid Cache** replaces Redis/Memcached for application caching
- **Solid Cable** replaces Redis for Action Cable WebSockets

**Why?**: Simplifies infrastructure, reduces operational complexity, leverages PostgreSQL's capabilities.

### Hotwire-First Frontend

Server-rendered HTML with progressive enhancement:

- **Turbo Drive**: SPA-like navigation without full page reloads
- **Turbo Frames**: Scoped partial page updates
- **Turbo Streams**: Real-time DOM updates
- **Stimulus**: Lightweight JavaScript controllers

**Why?**: Faster development, better SEO, reduced frontend complexity, leverages Rails strengths.

### Session-Based Authentication

Database-backed sessions instead of JWT tokens:

- Session records in database with user_agent and ip_address tracking
- Signed, httponly cookies for session ID
- `Current.session` for request-scoped access
- Supports multiple concurrent sessions per user

**Why?**: Better security, easier revocation, audit trail, simpler implementation.

## Application Features

### Core Features

**Authentication & User Management**:
- Session-based authentication with database-backed sessions
- OAuth integration (Google, GitHub)
- Multiple concurrent sessions per user
- Session tracking (IP address, user agent)

**Event Tracking System**:
- Polymorphic event tracking for user actions
- Metadata storage in JSONB
- Trackable for any model (users, signups, deployments, etc.)

**Health Monitoring**:
- Liveness probe (`/health/live`)
- Readiness probe (`/health/ready`)
- Full health dashboard (`/health`) with system metrics
- Database connectivity checks
- Deployment tracking integration

**Deployment Tracking**:
- Automatic deployment recording
- Version tracking with git SHA
- Deployment status monitoring
- Health check integration

**Content Management**:
- Blog system with markdown support
- Admin dashboard for content management
- SEO-optimized with sitemap generation

### Infrastructure Features

**Solid Stack** (Database-Backed Services):
- Solid Queue for background jobs
- Solid Cache for application caching
- Solid Cable for WebSocket connections
- All services use PostgreSQL (no Redis required)

**Monitoring & Observability**:
- Health check endpoints
- Event tracking system
- Deployment monitoring
- Error tracking integration points

## Application Structure

```
app/
├── controllers/
│   ├── concerns/              # Shared controller behavior (Authentication, RateLimiting)
│   ├── sessions/              # OAuth providers under sessions namespace
│   └── *.rb                   # Resource controllers
├── models/
│   ├── concerns/              # Shared model behavior
│   └── *.rb                   # Domain models
├── views/
│   ├── layouts/               # Application layouts
│   ├── shared/                # Reusable partials
│   └── [resource]/            # Resource-specific views
├── javascript/
│   ├── controllers/           # Stimulus controllers
│   └── application.js         # JavaScript entry point
├── jobs/                      # Background jobs (Solid Queue)
├── mailers/                   # Email templates
└── helpers/                   # View helpers

config/
├── initializers/              # App configuration
├── database.yml               # Database config (Solid adapters)
├── queue.yml                  # Solid Queue config
├── cache.yml                  # Solid Cache config
└── deploy.yml                 # Kamal deployment config

terraform/                     # AWS infrastructure as code
├── main.tf                    # Core infrastructure
├── variables.tf               # Configuration variables
└── outputs.tf                 # Exported values
```

## Data Flow

### Request Cycle

1. **HTTP Request** → Puma web server
2. **Middleware Stack** → CSRF protection, cookies, sessions
3. **Router** → Routes to controller action
4. **Authentication** → `Authentication` concern checks session
5. **Controller** → Business logic, model interactions
6. **View** → Server-rendered HTML with Turbo/Stimulus
7. **Response** → HTML, Turbo Stream, or JSON

### Turbo Frame Flow

1. **User Action** → Click link or submit form inside `<turbo-frame>`
2. **Turbo Intercept** → AJAX request with `Turbo-Frame` header
3. **Server Response** → Returns partial HTML with matching frame ID
4. **DOM Update** → Turbo replaces frame content without full page reload

### Turbo Stream Flow

1. **Controller Action** → Responds with `format.turbo_stream`
2. **Turbo Stream Template** → Multiple DOM operations (append, prepend, replace, etc.)
3. **Client Processing** → Turbo applies all stream actions in sequence
4. **DOM Update** → Page updates without JavaScript

### Background Job Flow

1. **Job Enqueue** → `MyJob.perform_later(args)`
2. **Solid Queue** → Stores job in database with priority and schedule
3. **Worker Process** → Polls database for ready jobs
4. **Job Execution** → Runs job in background process
5. **Completion** → Job marked complete or scheduled for retry on failure

## Security Architecture

### Defense in Depth

- **Authentication Layer**: Session-based auth with secure cookies
- **Authorization Layer**: Controller-level checks with concerns
- **Rate Limiting**: Rack-based rate limiting on sensitive actions
- **CSRF Protection**: Rails CSRF tokens on all state-changing requests
- **Parameter Filtering**: Strong parameters prevent mass assignment
- **SQL Injection**: ActiveRecord parameterized queries
- **XSS Protection**: ERB auto-escapes HTML by default
- **Secrets Management**: Rails credentials or environment variables

### OAuth Security

- **CSRF Protection**: `omniauth-rails_csrf_protection` gem
- **State Parameter**: Validates OAuth callbacks
- **HTTPS Only**: OAuth redirects require HTTPS in production
- **Credential Storage**: Environment variables or encrypted credentials

## Deployment Architecture

### Kamal Deployment (Docker)

```
┌─────────────────────────────────────┐
│  Internet (HTTPS)                   │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  Thruster (Asset Compression +      │
│            Caching)                  │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  Puma (App Server)                  │
│  - Web requests                     │
│  - Solid Queue workers (in-process) │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  PostgreSQL Database                │
│  - Application data                 │
│  - Job queue (Solid Queue)          │
│  - Cache entries (Solid Cache)      │
└─────────────────────────────────────┘
```

### Terraform Deployment (AWS)

```
┌─────────────────────────────────────┐
│  Internet (HTTPS)                   │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  AWS App Runner                     │
│  - Auto-scaling containers          │
│  - HTTPS termination                │
│  - Health checks                    │
└─────────────┬───────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  ECR (Docker Registry)              │
│  - Container images                 │
└─────────────────────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  RDS PostgreSQL                     │
│  - Multi-AZ deployment              │
│  - Automated backups                │
└─────────────────────────────────────┘
              │
┌─────────────▼───────────────────────┐
│  Secrets Manager                    │
│  - Database credentials             │
│  - OAuth secrets                    │
│  - Rails secret_key_base            │
└─────────────────────────────────────┘
```

## Scalability Considerations

### Horizontal Scaling

- **App Servers**: Add more Puma instances (Kamal) or increase App Runner instances (AWS)
- **Database**: Use read replicas for read-heavy workloads
- **Background Jobs**: Add more Solid Queue workers
- **Assets**: CDN for static assets (Thruster caching for Kamal)

### Vertical Scaling

- **Database**: Upgrade RDS instance size
- **App Server**: Increase container resources
- **Workers**: Tune Puma worker/thread count

### Performance Optimization

- **Database Indexes**: Add indexes for frequently queried columns
- **N+1 Queries**: Use `includes` for associations
- **Fragment Caching**: Cache expensive view partials
- **HTTP Caching**: Use `stale?` and `fresh_when` for conditional requests
- **Asset Pipeline**: Precompile and compress assets
- **Solid Cache**: Cache expensive computations

## Monitoring & Observability

### Application Monitoring

- **Health Checks**: `/health` endpoint for uptime monitoring
- **Error Tracking**: Configure Sentry, Rollbar, or Honeybadger
- **Performance**: Monitor request duration, database queries
- **Job Queue**: Track job success/failure rates, queue depth

### Infrastructure Monitoring

- **Kamal**: Application logs via `kamal app logs`
- **AWS**: CloudWatch for App Runner metrics, RDS performance insights
- **Database**: Query performance, connection pool usage
- **Disk Space**: Monitor database and cache table sizes

## See Also

- [Authentication System](authentication.md) - Detailed auth implementation
- [Frontend Development](frontend.md) - Hotwire and Daisy UI patterns
- [Deployment Guide](deployment.md) - Terraform and Kamal details
