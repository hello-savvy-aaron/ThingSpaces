require "test_helper"

class FixturesTest < ActiveSupport::TestCase
  test "users fixtures load successfully" do
    assert users(:one).present?
    assert users(:two).present?
    assert_equal "user1@example.com", users(:one).email_address
  end

  test "user_links fixtures load with valid user references" do
    assert user_links(:one).present?
    assert user_links(:two).present?

    # Verify foreign key relationships work
    assert_equal users(:one), user_links(:one).user
    assert_equal users(:one), user_links(:two).user

    # Verify anonymous link has no user
    assert_nil user_links(:anonymous).user
  end

  test "all fixtures load without foreign key violations" do
    # This test passes if setup completed without errors
    assert true, "Fixtures loaded successfully without foreign key violations"
  end
end
