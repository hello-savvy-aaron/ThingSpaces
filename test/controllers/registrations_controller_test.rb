require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should track registration started event on new" do
    assert_difference("Event.count") do
      get new_registration_url
    end

    event = Event.last
    assert_equal Event::REGISTRATION_STARTED, event.event_name
  end

  test "should track registration completed event on successful signup" do
    assert_difference([ "User.count", "Event.count" ]) do
      post registration_url, params: {
        user: {
          email_address: "newuser@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    event = Event.last
    assert_equal Event::REGISTRATION_COMPLETED, event.event_name
    assert_equal "newuser@example.com", event.metadata["email_address"]
  end
end
