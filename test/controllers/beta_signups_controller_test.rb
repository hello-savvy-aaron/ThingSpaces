require "test_helper"

class BetaSignupsControllerTest < ActionDispatch::IntegrationTest
  test "should create beta signup with valid email via turbo stream" do
    assert_difference("BetaSignup.count", 1) do
      post beta_signups_path, params: {
        beta_signup: { email_address: "test@example.com" }
      }, as: :turbo_stream
    end

    assert_response :success
    assert_match /turbo-stream/, @response.body
  end

  test "should not create beta signup with invalid email" do
    assert_no_difference("BetaSignup.count") do
      post beta_signups_path, params: {
        beta_signup: { email_address: "invalid" }
      }, as: :turbo_stream
    end

    assert_response :success
  end

  test "should send confirmation email after successful signup" do
    assert_enqueued_emails 1 do
      post beta_signups_path, params: {
        beta_signup: { email_address: "test@example.com" }
      }, as: :turbo_stream
    end
  end

  test "should track beta signup submitted event" do
    assert_difference([ "BetaSignup.count", "Event.count" ]) do
      post beta_signups_path, params: {
        beta_signup: { email_address: "test@example.com" }
      }
    end

    event = Event.last
    assert_equal Event::BETA_SIGNUP_SUBMITTED, event.event_name
    assert_equal "test@example.com", event.metadata["email_address"]
  end
end
