module Admin
  class DashboardsController < ApplicationController
    include AdminAuthorization

    def index
      @stats = {
        beta_signups: BetaSignup.count,
        deployments: Deployment.count,
        events: Event.count,
        notification_signups: NotificationSignup.count,
        posts: Post.count,
        user_links: UserLink.count,
        users: User.count
      }
    end
  end
end
