# frozen_string_literal: true

# Load application version from VERSION file
module ThingSpaces
  class Application
    VERSION_FILE = Rails.root.join("VERSION")
    VERSION = if VERSION_FILE.exist?
                VERSION_FILE.read.strip
    else
                "0.0.0"
    end.freeze

    # Semantic version components
    MAJOR, MINOR, PATCH = VERSION.split(".").map(&:to_i)

    def self.version
      VERSION
    end

    def self.version_info
      {
        version: VERSION,
        major: MAJOR,
        minor: MINOR,
        patch: PATCH,
        git_sha: ENV["GIT_SHA"] || `git rev-parse --short HEAD 2>/dev/null`.strip.presence || "unknown",
        deployed_at: ENV["DEPLOYED_AT"] || Time.current.iso8601
      }
    end
  end
end

# Make version easily accessible throughout the app
Rails.application.config.version = ThingSpaces::Application::VERSION
