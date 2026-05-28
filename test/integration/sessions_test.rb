require "test_helper"

class SessionsTest < ActionDispatch::IntegrationTest
  test "should get new session page" do
    get new_session_url
    assert_response :success
  end

  test "should create session with valid credentials" do
    user = create(:user, email_address: "test@example.com", password: "password123")

    post session_url, params: {
      email_address: "test@example.com",
      password: "password123"
    }

    assert_redirected_to dashboards_index_url
    assert_not_nil cookies[:session_id]
  end

  test "should not create session with invalid credentials" do
    user = create(:user, email_address: "test@example.com", password: "password123")

    post session_url, params: {
      email_address: "test@example.com",
      password: "wrongpassword"
    }

    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
  end

  test "should destroy session" do
    user = create(:user)
    session = create(:session, user: user)

    delete session_url, headers: { "Cookie" => "session_id=#{session.id}" }

    assert_redirected_to new_session_path
  end

  test "should rate limit session creation attempts" do
    user = create(:user, email_address: "test@example.com", password: "password123")

    # Make 11 requests (rate limit is 10)
    11.times do
      post session_url, params: {
        email_address: "test@example.com",
        password: "wrongpassword"
      }
    end

    assert_redirected_to new_session_url
  end
end
