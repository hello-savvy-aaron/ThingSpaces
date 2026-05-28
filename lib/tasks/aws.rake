# frozen_string_literal: true

namespace :aws do
  desc "Deploy to AWS App Runner (builds and pushes Docker image, then applies Terraform)"
  task :deploy do
    puts ""
    puts "🚀 Starting AWS deployment..."
    puts ""

    # Verify we're in the project root
    unless File.exist?("deploy.sh")
      puts "❌ Error: deploy.sh not found"
      puts "   Make sure you're in the project root directory"
      exit 1
    end

    # Execute the deployment script
    system("bash", "deploy.sh") || begin
      puts ""
      puts "❌ Deployment failed"
      exit 1
    end

    puts ""
    puts "✅ Deployment complete!"
  end

  desc "Show deployment status from AWS App Runner"
  task :status do
    service_arn = "arn:aws:apprunner:us-east-1:320214163020:service/thing-spaces-production/ecf73b1477884ff18b8d83d2bffc73fd"

    puts "📊 Fetching deployment status..."
    puts ""

    system("aws", "--profile", "app-studio", "apprunner", "describe-service",
           "--service-arn", service_arn,
           "--query", "Service.{Status:Status,ServiceUrl:ServiceUrl,UpdatedAt:UpdatedAt}",
           "--output", "table")
  end

  desc "Show recent deployment operations from AWS App Runner"
  task :operations do
    service_arn = "arn:aws:apprunner:us-east-1:320214163020:service/thing-spaces-production/ecf73b1477884ff18b8d83d2bffc73fd"

    puts "📋 Fetching recent operations..."
    puts ""

    system("aws", "--profile", "app-studio", "apprunner", "list-operations",
           "--service-arn", service_arn,
           "--max-results", "10",
           "--query", "OperationSummaryList[*].{Type:Type,Status:Status,StartedAt:StartedAt,EndedAt:EndedAt}",
           "--output", "table")
  end

  desc "Show application logs from AWS App Runner"
  task :logs do
    puts "📜 Fetching application logs from CloudWatch..."
    puts ""
    puts "⚠️  Note: This requires proper CloudWatch permissions"
    puts "   Log group: /aws/apprunner/thing-spaces-production"
    puts ""

    # Show the command for manual execution
    puts "Run this command to view logs:"
    puts ""
    puts "  aws --profile app-studio logs tail /aws/apprunner/thing-spaces-production --follow"
    puts ""
  end

  desc "Show deployment history from database"
  task deployments: :environment do
    Rake::Task["deployment:recent"].invoke
  end
end

# Aliases for convenience
desc "Deploy to AWS (alias for aws:deploy)"
task deploy: "aws:deploy"
