# Store boot time for uptime calculations
Rails.application.config.booted_at = Time.current

# Auto-record deployment on first boot (optional)
# Uncomment to automatically create deployment records when app boots
#
# Rails.application.config.after_initialize do
#   # Only create deployment record if:
#   # 1. Database is migrated and Deployment table exists
#   # 2. GIT_SHA is set (indicates this is a real deployment)
#   # 3. No deployment exists for this SHA in this environment yet
#
#   if ActiveRecord::Base.connection.table_exists?('deployments') &&
#      ENV['GIT_SHA'].present? &&
#      Deployment.where(git_sha: ENV['GIT_SHA'], environment: Rails.env).none?
#
#     begin
#       Deployment.record_deployment!(
#         git_sha: ENV['GIT_SHA'],
#         git_branch: ENV['GIT_BRANCH'],
#         build_id: ENV['BUILD_ID'],
#         deployed_by: ENV['DEPLOYED_BY'] || 'auto',
#         terraform_state_version: ENV['TERRAFORM_STATE_VERSION'],
#         notes: 'Auto-recorded on application boot'
#       )
#       Rails.logger.info "Deployment record created for SHA #{ENV['GIT_SHA'][0..7]}"
#     rescue => e
#       Rails.logger.error "Failed to create deployment record: #{e.message}"
#     end
#   end
# end
