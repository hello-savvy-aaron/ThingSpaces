class Admin::AnalyticsController < ApplicationController
  # For now, allow unauthenticated access - you can add authentication later
  allow_unauthenticated_access

  def index
    @stats = {
      today: Analytics.daily_stats(Date.today),
      yesterday: Analytics.daily_stats(Date.yesterday),
      last_7_days: Analytics.weekly_stats,
      last_30_days: Analytics.monthly_stats
    }

    @user_link_stats = Analytics.user_link_stats
    @user_stats = Analytics.user_stats
    @top_referrers = Analytics.top_referrers(limit: 10, days: 7)
    @event_breakdown = Analytics.event_breakdown(days: 7)
    @most_clicked_user_links = Analytics.most_clicked_user_links(limit: 10)
  end
end
