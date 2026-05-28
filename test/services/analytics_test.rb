require "test_helper"

class AnalyticsTest < ActiveSupport::TestCase
  test "daily_stats returns correct counts" do
    # Create test events for today
    Event.create!(event_name: Event::PAGE_VIEW, metadata: { ip_address: "127.0.0.1" })
    Event.create!(event_name: Event::QR_CODE_CLICKED, metadata: { ip_address: "127.0.0.1" })
    Event.create!(event_name: Event::BETA_SIGNUP_SUBMITTED, metadata: { ip_address: "192.168.1.1" })

    stats = Analytics.daily_stats(Date.today)

    assert_equal 3, stats[:total_events]
    assert_equal 1, stats[:page_views]
    assert_equal 1, stats[:qr_clicks]
    assert_equal 1, stats[:beta_signups]
    assert_equal 2, stats[:unique_ips]
  end

  test "user_link_stats returns total codes and clicks" do
    user_link = UserLink.create!
    Event.create!(
      event_name: Event::QR_CODE_CLICKED,
      metadata: { user_link_id: user_link.id }
    )

    stats = Analytics.user_link_stats

    assert stats[:total_codes] >= 1
    assert stats[:total_clicks] >= 1
  end
end
