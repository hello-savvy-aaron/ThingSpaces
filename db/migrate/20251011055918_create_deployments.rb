class CreateDeployments < ActiveRecord::Migration[8.0]
  def change
    create_table :deployments do |t|
      # Git information
      t.string :git_sha, null: false, limit: 40
      t.string :git_branch, limit: 255
      t.string :git_author, limit: 255
      t.text :git_message

      # Build and deploy metadata
      t.string :build_id, limit: 255
      t.string :environment, null: false, limit: 50
      t.string :deployed_by, limit: 255
      t.datetime :deployed_at, null: false
      t.string :status, null: false, default: 'pending', limit: 50
      t.integer :duration_seconds

      # Version information
      t.string :terraform_state_version, limit: 255
      t.string :rails_version, limit: 50
      t.string :ruby_version, limit: 50

      # Logs (limited size)
      t.text :build_log
      t.text :deploy_log
      t.text :notes

      # Rollback tracking
      t.references :previous_deployment, foreign_key: { to_table: :deployments }, index: true

      t.timestamps
    end

    # Indexes for fast queries
    add_index :deployments, :git_sha
    add_index :deployments, :environment
    add_index :deployments, :status
    add_index :deployments, :deployed_at
    add_index :deployments, [ :environment, :status, :deployed_at ], name: 'index_deployments_on_env_status_time'
  end
end
