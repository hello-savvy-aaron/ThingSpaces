# Stage 1: Build dependencies
FROM ruby:3.4.6 AS build

# Install build dependencies including Node.js
RUN apt-get update -qq && \
    apt-get install -y build-essential libpq-dev curl && \
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Enable corepack for Yarn 4+ support
RUN corepack enable

# Install bundler
RUN gem install bundler

# Set the working directory inside the container
WORKDIR /app

# Copy the Gemfile and Gemfile.lock to leverage Docker cache
COPY Gemfile Gemfile.lock ./

# Configure bundler to use precompiled gems
RUN bundle config set --local force_ruby_platform false

# Install gems into vendor/bundle (persists to image layer)
RUN bundle install --path vendor/bundle

# Copy package.json, yarn.lock, and .yarnrc.yml for Yarn 4+ dependencies
COPY package.json yarn.lock .yarnrc.yml ./

# Install yarn dependencies (including devDependencies needed for Tailwind build)
# yarn install --immutable uses yarn.lock for exact versions (Yarn 4+ equivalent of --frozen-lockfile)
RUN yarn install --immutable

# Copy application code FIRST (needed for Rails to load properly)
COPY . .

# Build Tailwind CSS with Yarn 4 DURING Docker build
# This ensures production always has the latest CSS with DaisyUI components
RUN yarn build

# Precompile assets (this uses Propshaft to copy assets to public/assets/)
# The freshly-built CSS from app/assets/builds/tailwind.css will be copied to public/assets/
RUN RAILS_ENV=production SECRET_KEY_BASE=dummy bundle exec rails assets:precompile

# Stage 2: Production image
FROM ruby:3.4.6-slim

# Install runtime dependencies
RUN apt-get update -qq && \
    apt-get install -y libpq5 && \
    rm -rf /var/lib/apt/lists/*

# Set the working directory inside the container
WORKDIR /app

# Copy the vendored gems from the build stage
COPY --from=build /app/vendor/bundle /app/vendor/bundle

# Copy the rest of the application code
COPY . .

# Copy the precompiled assets from the build stage (contains fingerprinted CSS files)
COPY --from=build /app/public/assets /app/public/assets

# Set environment variables for Ruby
ENV BUNDLE_PATH=/app/vendor/bundle \
    BUNDLE_APP_CONFIG=/app/vendor/bundle \
    BUNDLE_BIN=/app/vendor/bundle/bin \
    RAILS_SERVE_STATIC_FILES=true \
    RAILS_LOG_TO_STDOUT=true

# Copy entrypoint script
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Set the command to run your application
# Runs migrations then starts Puma
ENTRYPOINT ["docker-entrypoint.sh"]

# Expose the port your application listens on
EXPOSE 8080
