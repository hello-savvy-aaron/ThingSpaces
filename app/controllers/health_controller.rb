class HealthController < ApplicationController
  # Skip authentication for health checks (needed for load balancers)
  allow_unauthenticated_access only: [ :live, :ready, :show ]

  # Rate limiting to prevent abuse
  before_action :check_rate_limit, only: [ :show ]

  # GET /health/live
  # Liveness probe - just returns 200 if Rails can respond
  # Used by Kubernetes/ELB health checks
  def live
    render plain: "OK", status: :ok
  end

  # GET /health/ready
  # Readiness probe - checks if app can serve traffic
  # Returns 503 if any critical dependency is down
  def ready
    if HealthChecker.ready?
      render json: { status: "ready" }, status: :ok
    else
      render json: { status: "not ready" }, status: :service_unavailable
    end
  end

  # GET /health (HTML or JSON)
  # Full health dashboard with all details
  def show
    respond_to do |format|
      format.html do
        # In production, require authentication for HTML dashboard
        if Rails.env.production? && !authenticated?
          redirect_to new_session_path, alert: "Authentication required"
          return
        end

        @health_status = HealthChecker.status
        @recent_deployments = Deployment.current_environment.recent.limit(10)
      end

      format.json do
        # JSON is always public for monitoring tools
        render json: HealthChecker.status
      end
    end
  end

  private

  def check_rate_limit
    # Simple rate limiting: max 60 requests per minute per IP
    key = "health_check:#{request.remote_ip}"
    count = Rails.cache.increment(key, 1, expires_in: 1.minute)

    if count.nil?
      Rails.cache.write(key, 1, expires_in: 1.minute)
    elsif count > 60
      render json: { error: "Rate limit exceeded" }, status: :too_many_requests
    end
  end
end
