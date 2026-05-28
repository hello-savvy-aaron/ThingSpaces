require "test_helper"

class UserPasswordTest < ActiveSupport::TestCase
  test "password must be at least 8 characters on registration" do
    user = User.new(
      email_address: "test@example.com",
      password: "short7",
      password_confirmation: "short7"
    )

    assert_not user.valid?(:registration)
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "password accepts exactly 8 characters on registration" do
    user = User.new(
      email_address: "test@example.com",
      password: "exactly8",
      password_confirmation: "exactly8"
    )

    assert user.valid?(:registration)
    assert user.errors[:password].empty?
  end

  test "password accepts more than 8 characters on registration" do
    user = User.new(
      email_address: "test@example.com",
      password: "morethan8chars",
      password_confirmation: "morethan8chars"
    )

    assert user.valid?(:registration)
    assert user.errors[:password].empty?
  end
end
