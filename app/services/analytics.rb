class Analytics
  # Get stats for a specific date
  def self.daily_stats(date = Date.today)
    {
      total_events: Event.where(created_at: date.all_day).count,
      page_views: Event.where(event_name: Event::PAGE_VIEW, created_at: date.all_day).count,
      qr_clicks: Event.where(event_name: Event::QR_CODE_CLICKED, created_at: date.all_day).count,
      beta_signups: Event.where(event_name: Event::BETA_SIGNUP_SUBMITTED, created_at: date.all_day).count,
      registrations: Event.where(event_name: Event::REGISTRATION_COMPLETED, created_at: date.all_day).count,
      unique_ips: Event.where(created_at: date.all_day).distinct.pluck(Arel.sql("metadata->>'ip_address'")).compact.count
    }
  end

  # Get stats for the last 7 days
  def self.weekly_stats
    start_date = 6.days.ago.beginning_of_day
    end_date = Time.current

    {
      total_events: Event.where(created_at: start_date..end_date).count,
      page_views: Event.where(event_name: Event::PAGE_VIEW, created_at: start_date..end_date).count,
      qr_clicks: Event.where(event_name: Event::QR_CODE_CLICKED, created_at: start_date..end_date).count,
      beta_signups: Event.where(event_name: Event::BETA_SIGNUP_SUBMITTED, created_at: start_date..end_date).count,
      registrations: Event.where(event_name: Event::REGISTRATION_COMPLETED, created_at: start_date..end_date).count,
      unique_ips: Event.where(created_at: start_date..end_date).distinct.pluck(Arel.sql("metadata->>'ip_address'")).compact.count
    }
  end

  # Get stats for the last 30 days
  def self.monthly_stats
    start_date = 29.days.ago.beginning_of_day
    end_date = Time.current

    {
      total_events: Event.where(created_at: start_date..end_date).count,
      page_views: Event.where(event_name: Event::PAGE_VIEW, created_at: start_date..end_date).count,
      qr_clicks: Event.where(event_name: Event::QR_CODE_CLICKED, created_at: start_date..end_date).count,
      beta_signups: Event.where(event_name: Event::BETA_SIGNUP_SUBMITTED, created_at: start_date..end_date).count,
      registrations: Event.where(event_name: Event::REGISTRATION_COMPLETED, created_at: start_date..end_date).count,
      unique_ips: Event.where(created_at: start_date..end_date).distinct.pluck(Arel.sql("metadata->>'ip_address'")).compact.count
    }
  end

  # Get top referrers
  def self.top_referrers(limit: 10, days: 7)
    start_date = (days - 1).days.ago.beginning_of_day

    Event.where(created_at: start_date..Time.current)
         .where("metadata->>'referer' IS NOT NULL")
         .where("metadata->>'referer' != ''")
         .group(Arel.sql("metadata->>'referer'"))
         .count
         .sort_by { |_, count| -count }
         .first(limit)
         .to_h
  end

  # Get event breakdown by type
  def self.event_breakdown(days: 7)
    start_date = (days - 1).days.ago.beginning_of_day

    Event.where(created_at: start_date..Time.current)
         .group(:event_name)
         .count
         .sort_by { |_, count| -count }
         .to_h
  end

  # Get daily event counts for charting
  def self.daily_event_counts(days: 7)
    start_date = (days - 1).days.ago.beginning_of_day

    Event.where(created_at: start_date..Time.current)
         .group_by_day(:created_at, time_zone: Time.zone)
         .count
  end

  # Get user link stats
  def self.user_link_stats
    {
      total_codes: UserLink.count,
      total_clicks: Event.where(event_name: Event::QR_CODE_CLICKED).count,
      codes_with_clicks: Event.where(event_name: Event::QR_CODE_CLICKED)
                              .distinct
                              .pluck(Arel.sql("metadata->>'user_link_id'"))
                              .count,
      most_clicked: most_clicked_user_links(limit: 5)
    }
  end

  # Get most clicked user links
  def self.most_clicked_user_links(limit: 10)
    Event.where(event_name: Event::QR_CODE_CLICKED)
         .group(Arel.sql("metadata->>'user_link_id'"))
         .count
         .sort_by { |_, count| -count }
         .first(limit)
         .map do |user_link_id, count|
           user_link = UserLink.find_by(id: user_link_id)
           {
             user_link: user_link,
             url: user_link&.metadata&.dig("url"),
             short_code: user_link&.short_code,
             clicks: count
           }
         end
  end

  # Get user stats
  def self.user_stats
    {
      total_users: User.count,
      users_with_user_links: UserLink.where.not(user_id: nil).distinct.count(:user_id),
      authenticated_events: Event.where.not(user_id: nil).count,
      anonymous_events: Event.where(user_id: nil).count
    }
  end
end
