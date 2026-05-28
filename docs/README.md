# Documentation Index

Welcome to the documentation for this Rails 8 application template. This guide will help you navigate all available documentation.

## Quick Start

**New to this project?** Start here:
1. Read [README.md](../README.md) for setup instructions
2. Review [CLAUDE.md](../CLAUDE.md) for critical rules and patterns
3. Browse [Patterns Guide](patterns.md) for real-world examples

## Documentation Structure

### 🎯 Essential Reading

**[Patterns Guide](patterns.md)** - START HERE!
- Real-world patterns from this application
- Database, authentication, Stimulus, Hotwire patterns
- Event tracking, health checks, deployment tracking
- Best practices and pattern selection guide

**[Architecture Overview](architecture.md)**
- Technology stack and decisions
- Application features and structure
- Data flow and request cycle
- Scalability and monitoring

**[Frontend Development](frontend.md)**
- Hotwire (Turbo + Stimulus) patterns
- Daisy UI and Scalo design system
- Real Stimulus controller examples
- Tailwind CSS patterns

### 📚 Development Guides

**[Development Workflow](development.md)**
- Initial setup and daily workflow
- Common tasks and commands
- Debugging and troubleshooting
- Branch strategy and commit conventions

**[Conventions & Standards](conventions.md)**
- Naming conventions
- Code organization
- Hotwire and Stimulus patterns
- Security and database patterns

**[Authentication System](authentication.md)**
- Session-based authentication
- OAuth integration (Google, GitHub)
- Session management
- Security features

### 🧪 Testing & Quality

**[Testing Quick Guide](testing-quick-guide.md)** ⚡
- Quick reference for AI contributors
- 2-3 small tests per change
- Real-world testing examples
- AI testing decisions log

**[Testing Guide](testing.md)**
- Unit, integration, system tests
- Fixtures and test helpers
- Turbo/Stimulus testing
- CI/CD integration

**[SRE Documentation](SRE/README.md)** 🚨
- Post mortem process
- Incident response
- AI assistant guidelines
- Reliability best practices

### 🚀 Deployment

**[Deployment Guide](deployment.md)**
- AWS deployment with Terraform
- Kamal deployment
- ARM64 architecture details
- Troubleshooting guide

**[DEPLOYMENT.md](DEPLOYMENT.md)**
- Technical ARM64 explanation
- Multi-architecture manifests
- Docker build process

## Documentation by Topic

### By Technology

**Rails 8**
- [Architecture](architecture.md) - Solid Stack, conventions
- [Patterns](patterns.md) - Rails 8 patterns
- [Conventions](conventions.md) - Rails conventions

**Hotwire (Turbo + Stimulus)**
- [Frontend Guide](frontend.md) - Comprehensive Hotwire guide
- [Patterns](patterns.md#hotwire-patterns) - Real-world examples
- [Conventions](conventions.md#hotwire-patterns) - Best practices

**Database & PostgreSQL**
- [Patterns](patterns.md#database-patterns) - Migrations, JSONB, polymorphic
- [Architecture](architecture.md) - Solid Stack (Queue, Cache, Cable)

**Authentication**
- [Authentication](authentication.md) - Complete auth system
- [Patterns](patterns.md#authentication-patterns) - Session & OAuth

**Testing**
- [Testing Quick Guide](testing-quick-guide.md) - Quick reference
- [Testing](testing.md) - Comprehensive testing

### By Task

**Setting Up Project**
1. [README.md](../README.md) - Prerequisites and setup
2. [Development](development.md#initial-setup) - Detailed setup
3. [Deployment](deployment.md#first-time-setup) - Infrastructure setup

**Building Features**
1. [Patterns](patterns.md) - Choose appropriate pattern
2. [Frontend](frontend.md) - UI implementation
3. [Testing Quick Guide](testing-quick-guide.md) - Add tests

**Deploying to Production**
1. [Deployment](deployment.md) - Deployment process
2. [DEPLOYMENT.md](DEPLOYMENT.md) - Technical details
3. [Development](development.md#version-management) - Version bumping

**Debugging Issues**
1. [Development](development.md#troubleshooting) - Common issues
2. [SRE](SRE/README.md) - Post mortem process
3. [Deployment](deployment.md#troubleshooting) - Deployment issues

## Additional Resources

### Project-Specific Documentation

**[Marketing Strategy](marketing-strategy.md)**
- Project-specific marketing documentation

**[Yarn 4 Upgrade](yarn4-upgrade.md)**
- Technical upgrade notes

### External Resources

**Rails 8**
- [Rails Guides](https://guides.rubyonrails.org/)
- [Rails API Docs](https://api.rubyonrails.org/)

**Hotwire**
- [Hotwire](https://hotwired.dev/)
- [Turbo](https://turbo.hotwired.dev/)
- [Stimulus](https://stimulus.hotwired.dev/)

**Design System**
- [Tailwind CSS](https://tailwindcss.com/docs)
- [Daisy UI](https://daisyui.com/)
- [Scalo Template](https://scalo.daisyui.com/)

**Infrastructure**
- [Solid Queue](https://github.com/rails/solid_queue)
- [Kamal](https://kamal-deploy.org/)
- [Terraform AWS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## Contributing to Documentation

When adding new documentation:

1. **Follow existing structure** - Match the style and format
2. **Add to this index** - Update appropriate sections
3. **Cross-reference** - Link to related documentation
4. **Include examples** - Real code examples are best
5. **Keep it current** - Update when code changes

### Documentation Standards

- Use markdown (.md files)
- Include table of contents for long documents
- Add code examples with syntax highlighting
- Provide both conceptual and practical information
- Link to external resources where appropriate

---

**Need help?** Check [CLAUDE.md](../CLAUDE.md) for AI assistant guidance or [Development](development.md) for getting help.
