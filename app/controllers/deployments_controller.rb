class DeploymentsController < ApplicationController
  # Require authentication in production
  before_action :redirect_to_login_if_unauthenticated, if: -> { Rails.env.production? }

  # GET /deployments
  def index
    @deployments = Deployment.order(deployed_at: :desc).limit(100)

    # Filter by environment if specified
    if params[:environment].present?
      @deployments = @deployments.for_environment(params[:environment])
    end

    # Filter by status if specified
    if params[:status].present?
      @deployments = @deployments.where(status: params[:status])
    end

    respond_to do |format|
      format.html
      format.json { render json: @deployments }
    end
  end

  # GET /deployments/:id
  def show
    @deployment = Deployment.find(params[:id])

    respond_to do |format|
      format.html
      format.json { render json: @deployment }
    end
  end

  # POST /deployments (API endpoint for recording deployments)
  def create
    # Validate API token in production
    if Rails.env.production?
      validate_api_token!
    end

    @deployment = Deployment.new(deployment_params)

    if @deployment.save
      render json: @deployment, status: :created
    else
      render json: { errors: @deployment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def deployment_params
    params.require(:deployment).permit(
      :git_sha, :git_branch, :git_author, :git_message,
      :build_id, :environment, :deployed_by, :deployed_at,
      :status, :duration_seconds,
      :terraform_state_version, :rails_version, :ruby_version,
      :build_log, :deploy_log, :notes,
      :previous_deployment_id
    )
  end

  def redirect_to_login_if_unauthenticated
    redirect_to new_session_path, alert: "Authentication required" unless authenticated?
  end

  def validate_api_token!
    token = request.headers["X-Deployment-Token"] || params[:api_token]
    expected_token = ENV["DEPLOYMENT_API_TOKEN"]

    if expected_token.blank?
      render json: { error: "API token not configured" }, status: :internal_server_error
      return
    end

    unless ActiveSupport::SecurityUtils.secure_compare(token.to_s, expected_token)
      render json: { error: "Invalid API token" }, status: :unauthorized
    end
  end
end
