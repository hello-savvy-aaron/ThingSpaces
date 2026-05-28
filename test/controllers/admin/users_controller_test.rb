require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin_user = create(:user, email_address: "admin@example.com")
    @admin_role = Role.create!(name: Role::ADMIN)
    @admin_user.roles << @admin_role

    @regular_user = create(:user, email_address: "user@example.com")
    @user_role = Role.create!(name: Role::USER)
    @regular_user.roles << @user_role
  end

  test "admin user can access admin users index" do
    sign_in_as @admin_user
    get admin_users_path

    assert_response :success
  end

  test "non-admin user cannot access admin users index" do
    sign_in_as @regular_user
    get admin_users_path

    assert_redirected_to root_path
  end

  test "unauthenticated user cannot access admin users index" do
    get admin_users_path

    assert_redirected_to new_session_path
  end
end
