require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "should track page view event" do
    assert_difference("Event.count") do
      post events_path, params: {
        event_name: Event::PAGE_VIEW,
        metadata: {
          url: "https://example.com/page",
          path: "/page"
        }
      }, as: :json
    end

    assert_response :success

    event = Event.last
    assert_equal Event::PAGE_VIEW, event.event_name
    assert_equal "https://example.com/page", event.metadata["url"]
  end

  test "should reject invalid event names" do
    assert_no_difference("Event.count") do
      post events_path, params: {
        event_name: "invalid_event",
        metadata: {}
      }, as: :json
    end

    assert_response :unprocessable_entity
  end

  test "should track beta modal opened event" do
    assert_difference("Event.count") do
      post events_path, params: {
        event_name: Event::BETA_MODAL_OPENED,
        metadata: {}
      }, as: :json
    end

    assert_response :success
  end
end
