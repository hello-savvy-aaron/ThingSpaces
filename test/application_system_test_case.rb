require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Use headless Chrome for SPEED
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Turbo-specific helpers
  def assert_turbo_stream(action:, target:)
    assert_selector "turbo-stream[action='#{action}'][target='#{target}']", visible: false
  end

  def within_turbo_frame(id, &block)
    within("turbo-frame##{id}", &block)
  end
end
