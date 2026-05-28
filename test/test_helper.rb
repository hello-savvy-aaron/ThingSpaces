ENV["RAILS_ENV"] ||= "test"

# Code coverage - must be first
require "simplecov"
SimpleCov.start "rails" do
  add_filter "/test/"
  add_filter "/config/"
  add_filter "/vendor/"

  add_group "Models", "app/models"
  add_group "Controllers", "app/controllers"
  add_group "Jobs", "app/jobs"
  add_group "Mailers", "app/mailers"

  # Only enforce coverage minimums when explicitly requested
  if ENV["COVERAGE_STRICT"]
    minimum_coverage 80
    minimum_coverage_by_file 70
  end
end

if ENV["CI"]
  require "simplecov-console"
  SimpleCov.formatter = SimpleCov::Formatter::Console
end

require_relative "../config/environment"
require "rails/test_help"
require "minitest/reporters"
require "mocha/minitest"
require "webmock/minitest"

# Include file upload helpers for all tests
include ActionDispatch::TestProcess

# Configure OmniAuth for testing
OmniAuth.config.test_mode = true
OmniAuth.config.logger = Rails.logger

# Better test output
Minitest::Reporters.use! [
  Minitest::Reporters::DefaultReporter.new(color: true, slow_count: 5)
]

# Block all HTTP requests by default
WebMock.disable_net_connect!(allow_localhost: true)

module ActiveSupport
  class TestCase
    # Run tests in parallel for SPEED
    parallelize(workers: :number_of_processors)

    # Use fixtures for SPEED (faster than factories)
    fixtures :all

    # Include FactoryBot for complex test data
    include FactoryBot::Syntax::Methods

    # Set default URL options for route helpers in tests
    Rails.application.routes.default_url_options[:host] = "example.com"

    # Parallelize setup hook
    parallelize_setup do |worker|
      SimpleCov.command_name "#{SimpleCov.command_name}-#{worker}"
    end

    # Parallelize teardown hook
    parallelize_teardown do |worker|
      SimpleCov.result
    end

    # Shoulda matchers
    Shoulda::Matchers.configure do |config|
      config.integrate do |with|
        with.test_framework :minitest
        with.library :rails
      end
    end
  end
end

# Integration test helpers
module ActionDispatch
  class IntegrationTest
    # Helper to sign in a user for integration tests
    # Note: This posts to the session endpoint, which redirects to the dashboard
    # For factory-created users, password is "password123"
    # For fixture users, password is "password"
    def sign_in_as(user, password: "password123")
      post session_url, params: { email_address: user.email_address, password: password }
      follow_redirect! if response.redirect?
    end
  end
end
