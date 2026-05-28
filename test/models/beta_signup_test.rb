# == Schema Information
#
# Table name: beta_signups
#
#  id            :bigint           not null, primary key
#  confirmed_at  :datetime
#  email_address :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#
# Indexes
#
#  index_beta_signups_on_email_address  (email_address) UNIQUE
#
require "test_helper"

class BetaSignupTest < ActiveSupport::TestCase
  test "should require email address" do
    beta_signup = BetaSignup.new
    assert_not beta_signup.valid?
    assert_includes beta_signup.errors[:email_address], "can't be blank"
  end

  test "should validate email format" do
    beta_signup = BetaSignup.new(email_address: "invalid_email")
    assert_not beta_signup.valid?
    assert_includes beta_signup.errors[:email_address], "is invalid"
  end

  test "should normalize email to lowercase" do
    beta_signup = BetaSignup.create!(email_address: "TEST@EXAMPLE.COM")
    assert_equal "test@example.com", beta_signup.email_address
  end

  test "should not allow duplicate email addresses" do
    BetaSignup.create!(email_address: "test@example.com")
    duplicate = BetaSignup.new(email_address: "test@example.com")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email_address], "has already been taken"
  end

  test "should mark as confirmed" do
    beta_signup = BetaSignup.create!(email_address: "test@example.com")
    assert_not beta_signup.confirmed?

    beta_signup.mark_as_confirmed!
    assert beta_signup.confirmed?
    assert_not_nil beta_signup.confirmed_at
  end
end
