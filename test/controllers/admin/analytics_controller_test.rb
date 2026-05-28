require "test_helper"

class Admin::AnalyticsControllerTest < ActionDispatch::IntegrationTest
  test "should display analytics dashboard" do
    # Create some test data
    Event.create!(event_name: Event::PAGE_VIEW, metadata: { ip_address: "127.0.0.1" })
    UserLink.create!

    get admin_analytics_path

    assert_response :success
    assert_select "h1", "Analytics Dashboard"
  end

  test "should show today's stats" do
    Event.create!(event_name: Event::PAGE_VIEW, metadata: { ip_address: "127.0.0.1" })

    get admin_analytics_path

    assert_response :success
    assert_match /Today's Page Views/, response.body
  end
end
