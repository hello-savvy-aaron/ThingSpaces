class HomesController < ApplicationController
  allow_unauthenticated_access
  layout "guest"

  def index
    # Redirect authenticated users to their appropriate landing page
    if authenticated?
      if Current.user.admin?
        redirect_to dashboards_index_path
      else
        redirect_to links_path
      end
      return
    end

    # Marketing page for unauthenticated users
    @user_link_count = UserLink.count

    # Get latest git commit info
    @git_commit = {
      sha: `git rev-parse --short HEAD`.strip,
      message: `git log -1 --format=%s`.strip
    }
  rescue => e
    # Fallback if git commands fail
    @git_commit = { sha: "unknown", message: "No commit info" }
  end
end
