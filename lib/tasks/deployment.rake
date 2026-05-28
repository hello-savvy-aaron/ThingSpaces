namespace :deployment do
  desc "Record a deployment in the deployments table"
  task :record, [ :status, :duration, :notes ] => :environment do |t, args|
    # Get git information
    git_sha = `git rev-parse HEAD`.strip
    git_branch = `git rev-parse --abbrev-ref HEAD`.strip
    git_author = `git log -1 --format='%an <%ae>'`.strip
    git_message = `git log -1 --format=%s`.strip

    # Get environment (default to production for deploy.sh)
    environment = ENV["RAILS_ENV"] || ENV["DEPLOY_ENV"] || "production"

    # Get deployment metadata
    deployed_by = ENV["USER"] || ENV["DEPLOYED_BY"] || "deploy-script"
    build_id = ENV["BUILD_ID"] || ENV["TIMESTAMP"]
    terraform_version = ENV["TERRAFORM_STATE_VERSION"]

    # Parse arguments
    status = args[:status] || "success"
    duration = args[:duration]&.to_i
    notes = args[:notes]

    # Get previous deployment for linking
    previous_deployment = Deployment.for_environment(environment)
                                   .successful
                                   .order(deployed_at: :desc)
                                   .first

    # Record the deployment
    deployment = Deployment.create!(
      git_sha: git_sha,
      git_branch: git_branch,
      git_author: git_author,
      git_message: git_message,
      build_id: build_id,
      environment: environment,
      deployed_by: deployed_by,
      deployed_at: Time.current,
      status: status,
      duration_seconds: duration,
      terraform_state_version: terraform_version,
      rails_version: Rails.version,
      ruby_version: RUBY_VERSION,
      notes: notes,
      previous_deployment: previous_deployment
    )

    puts "✅ Deployment recorded:"
    puts "   ID: #{deployment.id}"
    puts "   Environment: #{deployment.environment}"
    puts "   Git SHA: #{deployment.short_sha}"
    puts "   Branch: #{deployment.git_branch}"
    puts "   Status: #{deployment.status}"
    puts "   Deployed by: #{deployment.deployed_by}"
    puts "   Duration: #{deployment.duration_human}" if duration

    # Output the deployment ID for use in scripts
    File.write(".deployment_id", deployment.id.to_s)
  end

  desc "Update a deployment record"
  task :update, [ :deployment_id, :status, :duration, :notes ] => :environment do |t, args|
    deployment_id = args[:deployment_id] || File.read(".deployment_id").strip rescue nil

    unless deployment_id
      puts "❌ No deployment ID provided"
      exit 1
    end

    deployment = Deployment.find(deployment_id)

    deployment.update!(
      status: args[:status] || deployment.status,
      duration_seconds: args[:duration]&.to_i || deployment.duration_seconds,
      notes: args[:notes] || deployment.notes
    )

    puts "✅ Deployment updated:"
    puts "   ID: #{deployment.id}"
    puts "   Status: #{deployment.status}"
    puts "   Duration: #{deployment.duration_human}" if deployment.duration_seconds
  end

  desc "Mark deployment as failed with rollback info"
  task :failed, [ :deployment_id, :error_message ] => :environment do |t, args|
    deployment_id = args[:deployment_id] || File.read(".deployment_id").strip rescue nil

    unless deployment_id
      puts "❌ No deployment ID provided"
      exit 1
    end

    deployment = Deployment.find(deployment_id)

    deployment.update!(
      status: "failed",
      notes: args[:error_message] || "Deployment failed during execution"
    )

    puts "❌ Deployment marked as failed:"
    puts "   ID: #{deployment.id}"
    puts "   Error: #{deployment.notes}"
  end

  desc "Show recent deployments"
  task recent: :environment do
    deployments = Deployment.recent.limit(10)

    puts "\n📊 Recent Deployments:"
    puts "─" * 100
    printf "%-5s %-12s %-10s %-10s %-12s %-20s %s\n", "ID", "Environment", "Status", "Duration", "Deployed By", "SHA", "Message"
    puts "─" * 100

    deployments.each do |d|
      printf "%-5s %-12s %-10s %-10s %-12s %-20s %s\n",
             d.id,
             d.environment,
             d.status,
             d.duration_human,
             d.deployed_by.truncate(12),
             d.short_sha,
             d.git_message&.truncate(30) || "N/A"
    end

    puts "─" * 100
    puts "Total deployments: #{Deployment.count}"
    puts "Successful: #{Deployment.successful.count}"
    puts "Failed: #{Deployment.failed.count}"
  end
end
