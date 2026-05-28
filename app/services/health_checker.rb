class HealthChecker
  CACHE_TTL = 30.seconds
  TIMEOUT = 2.seconds

  class << self
    # Liveness check - super fast, no dependencies
    def live?
      true
    end

    # Readiness check - can we serve traffic?
    def ready?
      checks = {
        database: database_ready?,
        cache: cache_ready?,
        queue: queue_ready?
      }

      checks.values.all?
    end

    # Full health status with details
    def status
      Rails.cache.fetch("health_check_status", expires_in: CACHE_TTL) do
        {
          live: live?,
          ready: ready?,
          checks: detailed_checks,
          deployment: current_deployment_info,
          system: system_info,
          timestamp: Time.current.iso8601
        }
      end
    end

    private

    def detailed_checks
      {
        database: check_with_timeout(:database_check),
        cache: check_with_timeout(:cache_check),
        queue: check_with_timeout(:queue_check),
        cable: check_with_timeout(:cable_check)
      }
    end

    def check_with_timeout(method_name)
      Timeout.timeout(TIMEOUT) do
        send(method_name)
      end
    rescue => e
      { status: "fail", message: e.message }
    end

    # Database checks
    def database_ready?
      ActiveRecord::Base.connection.active?
    rescue
      false
    end

    def database_check
      start = Time.current
      ActiveRecord::Base.connection.execute("SELECT 1")
      duration = ((Time.current - start) * 1000).round(2)

      {
        status: "pass",
        latency_ms: duration,
        pool_size: ActiveRecord::Base.connection_pool.size,
        connections: ActiveRecord::Base.connection_pool.connections.size
      }
    rescue => e
      { status: "fail", message: e.message }
    end

    # Cache checks
    def cache_ready?
      Rails.cache.write("health_check", Time.current.to_i, expires_in: 10.seconds)
      Rails.cache.read("health_check").present?
    rescue
      false
    end

    def cache_check
      start = Time.current
      test_key = "health_check_#{SecureRandom.hex(4)}"
      Rails.cache.write(test_key, "test", expires_in: 10.seconds)
      result = Rails.cache.read(test_key)
      Rails.cache.delete(test_key)
      duration = ((Time.current - start) * 1000).round(2)

      if result == "test"
        { status: "pass", latency_ms: duration, adapter: cache_adapter_name }
      else
        { status: "fail", message: "Cache read/write mismatch" }
      end
    rescue => e
      { status: "fail", message: e.message }
    end

    # Queue checks (Solid Queue)
    def queue_ready?
      SolidQueue::Job.connection.active?
    rescue
      false
    end

    def queue_check
      start = Time.current
      count = SolidQueue::Job.count
      duration = ((Time.current - start) * 1000).round(2)

      {
        status: "pass",
        latency_ms: duration,
        pending_jobs: count,
        adapter: "solid_queue"
      }
    rescue => e
      { status: "fail", message: e.message }
    end

    # Cable checks (Solid Cable)
    def cable_check
      start = Time.current
      SolidCable::Message.connection.active?
      duration = ((Time.current - start) * 1000).round(2)

      {
        status: "pass",
        latency_ms: duration,
        adapter: "solid_cable"
      }
    rescue => e
      { status: "fail", message: e.message }
    end

    # Deployment information
    def current_deployment_info
      deployment = Deployment.current

      {
        git_sha: deployment&.git_sha || ENV["GIT_SHA"] || read_git_sha,
        short_sha: deployment&.short_sha || ENV["GIT_SHA"]&.[](0..7) || read_git_sha&.[](0..7),
        git_branch: deployment&.git_branch || ENV["GIT_BRANCH"] || read_git_branch,
        deployed_at: deployment&.deployed_at&.iso8601,
        deployed_by: deployment&.deployed_by,
        build_id: deployment&.build_id || ENV["BUILD_ID"],
        terraform_state: deployment&.terraform_state_version || ENV["TERRAFORM_STATE_VERSION"],
        environment: Rails.env,
        status: deployment&.status
      }
    end

    # System information
    def system_info
      {
        app_version: ThingSpaces::Application::VERSION,
        rails_version: Rails.version,
        ruby_version: RUBY_VERSION,
        ruby_platform: RUBY_PLATFORM,
        hostname: Socket.gethostname,
        pid: Process.pid,
        uptime_seconds: uptime_seconds,
        memory_mb: memory_usage_mb
      }
    end

    def uptime_seconds
      (Time.current - Rails.application.config.booted_at).to_i rescue nil
    end

    def memory_usage_mb
      `ps -o rss= -p #{Process.pid}`.to_i / 1024 rescue nil
    end

    def cache_adapter_name
      Rails.cache.class.name.demodulize
    end

    def read_git_sha
      return nil unless File.exist?(Rails.root.join(".git/HEAD"))
      `git rev-parse HEAD 2>/dev/null`.strip.presence
    rescue
      nil
    end

    def read_git_branch
      return nil unless File.exist?(Rails.root.join(".git/HEAD"))
      `git rev-parse --abbrev-ref HEAD 2>/dev/null`.strip.presence
    rescue
      nil
    end
  end
end
