#!/bin/bash
set -e

echo "==> Running database migrations..."
bundle exec rails db:migrate

echo "==> Starting Puma..."
exec bundle exec puma -C config/puma.rb
