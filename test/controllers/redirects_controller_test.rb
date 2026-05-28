require "test_helper"

class RedirectsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect to original URL" do
    user_link = UserLink.create_for_user(nil, { url: "https://example.com" })

    get short_url_path(short_code: user_link.short_code)

    assert_redirected_to "https://example.com"
    assert_response :moved_permanently
  end

  test "should track QR code click" do
    user_link = UserLink.create_for_user(nil, { url: "https://thingspaces.com" })

    assert_difference("Event.count") do
      get short_url_path(short_code: user_link.short_code)
    end

    event = Event.last
    assert_equal Event::QR_CODE_CLICKED, event.event_name
    assert_equal user_link.id, event.metadata["user_link_id"]
    assert_equal user_link.short_code, event.metadata["short_code"]
  end

  test "should return 404 for invalid short code" do
    get short_url_path(short_code: "invalid")

    assert_response :not_found
    assert_equal "QR code not found", response.body
  end

  test "should track authenticated user on redirect" do
    user = users(:one)
    post session_url, params: { email_address: user.email_address, password: "password" }

    user_link = UserLink.create_for_user(nil, { url: "https://example.com" })

    get short_url_path(short_code: user_link.short_code)

    event = Event.last
    assert_equal user, event.user
  end
end
