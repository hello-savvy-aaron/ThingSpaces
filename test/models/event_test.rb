# == Schema Information
#
# Table name: events
#
#  id         :bigint           not null, primary key
#  event_name :string           not null
#  metadata   :json
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint
#
# Indexes
#
#  index_events_on_created_at  (created_at)
#  index_events_on_event_name  (event_name)
#  index_events_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "should track event without user" do
    assert_difference("Event.count") do
      Event.track(Event::BETA_MODAL_OPENED, metadata: { source: "homepage" })
    end

    event = Event.last
    assert_equal Event::BETA_MODAL_OPENED, event.event_name
    assert_nil event.user
    assert_equal({ "source" => "homepage" }, event.metadata)
  end

  test "should track event with user" do
    user = users(:one)

    assert_difference("Event.count") do
      Event.track(Event::REGISTRATION_COMPLETED, user: user, metadata: { email_address: user.email_address })
    end

    event = Event.last
    assert_equal Event::REGISTRATION_COMPLETED, event.event_name
    assert_equal user, event.user
  end

  test "should require event_name" do
    event = Event.new
    assert_not event.valid?
    assert_includes event.errors[:event_name], "can't be blank"
  end
end
