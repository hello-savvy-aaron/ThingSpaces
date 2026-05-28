# == Schema Information
#
# Table name: users
#
#  id                :bigint           not null, primary key
#  email_address     :string           not null
#  name              :string
#  password_digest   :string           not null
#  phone_number      :string
#  phone_verified_at :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#  index_users_on_phone_number   (phone_number) UNIQUE
#
require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    user = build(:user)
    assert user.valid?
  end

  test "should require email_address" do
    user = build(:user, email_address: nil)
    assert_not user.valid?
    assert_includes user.errors[:email_address], "can't be blank"
  end

  test "should require valid email format" do
    user = build(:user, email_address: "invalid")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "is invalid"
  end

  test "should require unique email_address" do
    create(:user, email_address: "test@example.com")
    user = build(:user, email_address: "test@example.com")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "has already been taken"
  end

  test "should normalize email_address to lowercase" do
    user = create(:user, email_address: "TEST@EXAMPLE.COM")
    assert_equal "test@example.com", user.email_address
  end

  test "should require password on registration" do
    user = User.new(email_address: "test@example.com")
    user.save(context: :registration)
    assert_not user.valid?(:registration)
    assert_includes user.errors[:password], "can't be blank"
  end

  test "should require minimum password length" do
    user = build(:user, password: "short")
    assert_not user.valid?(:registration)
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "should have many sessions" do
    user = create(:user)
    create(:session, user: user)
    create(:session, user: user)
    assert_equal 2, user.sessions.count
  end

  test "should have many omni_auth_identities" do
    user = create(:user)
    create(:omni_auth_identity, user: user, provider: "google_oauth2")
    create(:omni_auth_identity, user: user, provider: "github")
    assert_equal 2, user.omni_auth_identities.count
  end

  test "should destroy dependent sessions" do
    user = create(:user)
    create(:session, user: user)
    assert_difference "Session.count", -1 do
      user.destroy
    end
  end

  test "should destroy dependent omni_auth_identities" do
    user = create(:user)
    create(:omni_auth_identity, user: user)
    assert_difference "OmniAuthIdentity.count", -1 do
      user.destroy
    end
  end

  test ".create_from_oauth should create user from OAuth data" do
    auth = OmniAuth::AuthHash.new({
      info: { email: "oauth@example.com" }
    })

    assert_difference "User.count", 1 do
      user = User.create_from_oauth(auth)
      assert_equal "oauth@example.com", user.email_address
      assert user.password_digest.present?
    end
  end

  # Role-based security tests
  test "should have roles association" do
    user = create(:user)
    role = Role.create!(name: "test_role")
    user.roles << role

    assert_equal 1, user.roles.count
    assert_equal "test_role", user.roles.first.name
  end

  test "has_role? returns true for assigned role" do
    user = create(:user)
    role = Role.create!(name: Role::USER)
    user.roles << role

    assert user.has_role?(Role::USER)
  end

  test "has_role? returns false for unassigned role" do
    user = create(:user)

    assert_not user.has_role?(Role::ADMIN)
  end

  test "admin? returns true for admin users" do
    user = create(:user)
    admin_role = Role.create!(name: Role::ADMIN)
    user.roles << admin_role

    assert user.admin?
  end

  test "admin? returns false for non-admin users" do
    user = create(:user)
    user_role = Role.create!(name: Role::USER)
    user.roles << user_role

    assert_not user.admin?
  end

  test "add_role adds role to user" do
    user = create(:user)
    Role.create!(name: Role::USER)

    assert_difference "user.roles.count", 1 do
      user.add_role(Role::USER)
    end
  end

  test "add_role does not add duplicate roles" do
    user = create(:user)
    role = Role.create!(name: Role::USER)
    user.roles << role

    assert_no_difference "user.roles.count" do
      user.add_role(Role::USER)
    end
  end
end
