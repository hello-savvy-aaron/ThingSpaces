# == Schema Information
#
# Table name: deployments
#
#  id                      :bigint           not null, primary key
#  build_log               :text
#  deploy_log              :text
#  deployed_at             :datetime         not null
#  deployed_by             :string(255)
#  duration_seconds        :integer
#  environment             :string(50)       not null
#  git_author              :string(255)
#  git_branch              :string(255)
#  git_message             :text
#  git_sha                 :string(40)       not null
#  notes                   :text
#  rails_version           :string(50)
#  ruby_version            :string(50)
#  status                  :string(50)       default("pending"), not null
#  terraform_state_version :string(255)
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  build_id                :string(255)
#  previous_deployment_id  :bigint
#
# Indexes
#
#  index_deployments_on_deployed_at             (deployed_at)
#  index_deployments_on_env_status_time         (environment,status,deployed_at)
#  index_deployments_on_environment             (environment)
#  index_deployments_on_git_sha                 (git_sha)
#  index_deployments_on_previous_deployment_id  (previous_deployment_id)
#  index_deployments_on_status                  (status)
#
# Foreign Keys
#
#  fk_rails_...  (previous_deployment_id => deployments.id)
#
class Deployment < ApplicationRecord
  # Associations
  belongs_to :previous_deployment, class_name: "Deployment", optional: true

  # Validations
  validates :git_sha, presence: true, length: { is: 40 }, format: { with: /\A[a-f0-9]{40}\z/ }
  validates :environment, presence: true, inclusion: { in: %w[development test staging production] }
  validates :deployed_at, presence: true
  validates :status, presence: true, inclusion: { in: %w[pending in_progress success failed rolled_back] }
  validates :duration_seconds, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :recent, -> { order(deployed_at: :desc).limit(50) }
  scope :for_environment, ->(env) { where(environment: env) }
  scope :successful, -> { where(status: "success") }
  scope :failed, -> { where(status: "failed") }
  scope :current_environment, -> { for_environment(Rails.env) }

  # Callbacks - truncate logs to prevent DB bloat
  before_save :truncate_logs

  # Class methods
  def self.current
    current_environment.successful.order(deployed_at: :desc).first
  end

  def self.record_deployment!(attributes = {})
    create!(
      git_sha: attributes[:git_sha] || current_git_sha,
      git_branch: attributes[:git_branch] || current_git_branch,
      git_author: attributes[:git_author],
      git_message: attributes[:git_message]&.truncate(500),
      build_id: attributes[:build_id] || ENV["BUILD_ID"],
      environment: attributes[:environment] || Rails.env,
      deployed_by: attributes[:deployed_by] || ENV["DEPLOYED_BY"] || "unknown",
      deployed_at: attributes[:deployed_at] || Time.current,
      status: attributes[:status] || "success",
      duration_seconds: attributes[:duration_seconds],
      terraform_state_version: attributes[:terraform_state_version] || ENV["TERRAFORM_STATE_VERSION"],
      rails_version: Rails.version,
      ruby_version: RUBY_VERSION,
      build_log: attributes[:build_log],
      deploy_log: attributes[:deploy_log],
      notes: attributes[:notes]
    )
  end

  # Instance methods
  def success?
    status == "success"
  end

  def failed?
    status == "failed"
  end

  def in_progress?
    status == "in_progress"
  end

  def short_sha
    git_sha[0..7]
  end

  def duration_human
    return "N/A" if duration_seconds.nil?

    if duration_seconds < 60
      "#{duration_seconds}s"
    else
      minutes = duration_seconds / 60
      seconds = duration_seconds % 60
      "#{minutes}m #{seconds}s"
    end
  end

  private

  def truncate_logs
    self.build_log = build_log&.truncate(50_000) if build_log_changed?
    self.deploy_log = deploy_log&.truncate(50_000) if deploy_log_changed?
    self.git_message = git_message&.truncate(500) if git_message_changed?
  end

  def self.current_git_sha
    @current_git_sha ||= begin
      if File.exist?(Rails.root.join(".git/HEAD"))
        `git rev-parse HEAD`.strip
      else
        ENV["GIT_SHA"] || ENV["REVISION"] || "unknown"
      end
    end
  end

  def self.current_git_branch
    @current_git_branch ||= begin
      if File.exist?(Rails.root.join(".git/HEAD"))
        `git rev-parse --abbrev-ref HEAD`.strip
      else
        ENV["GIT_BRANCH"] || "unknown"
      end
    end
  end
end
