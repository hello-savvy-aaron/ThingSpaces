require "test_helper"

class UserLinksControllerTest < ActionDispatch::IntegrationTest
  test "should generate QR code and track in database" do
    assert_difference("UserLink.count") do
      post generate_user_link_path, params: { url: "https://thingspaces.com" }, as: :turbo_stream
    end

    assert_response :success

    user_link = UserLink.last
    assert_equal "https://thingspaces.com", user_link.metadata["url"]
    assert_not_nil user_link.code
  end

  test "should generate QR code for authenticated user" do
    user = users(:one)
    post session_url, params: { email_address: user.email_address, password: "password" }
    unique_url = "https://authenticated-test-#{SecureRandom.hex(4)}.com"

    assert_difference("UserLink.count") do
      post generate_user_link_path, params: { url: unique_url }, as: :turbo_stream
    end

    user_link = UserLink.last
    assert_equal user, user_link.user
  end

  test "should handle blank URL" do
    assert_no_difference("UserLink.count") do
      post generate_user_link_path, params: { url: "" }, as: :turbo_stream
    end

    assert_response :unprocessable_entity
  end

  test "should store metadata with QR code" do
    unique_url = "https://metadata-test-#{SecureRandom.hex(4)}.com"
    post generate_user_link_path, params: { url: unique_url }, as: :turbo_stream

    user_link = UserLink.last
    assert_equal unique_url, user_link.metadata["url"]
    assert_not_nil user_link.metadata["ip_address"]
    # User agent might be nil in test environment
    assert user_link.metadata.key?("user_agent")
  end
end
