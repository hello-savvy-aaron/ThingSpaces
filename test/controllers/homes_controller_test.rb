require "test_helper"

class HomesControllerTest < ActionDispatch::IntegrationTest
  test "redirects admin users to dashboard" do
    # Create admin role if it doesn't exist
    admin_role = Role.find_or_create_by(name: Role::ADMIN)

    # Create admin user
    admin_user = User.create!(
      email_address: "admin_test@example.com",
      password: "password123",
      name: "Admin User"
    )
    admin_user.roles << admin_role

    post session_url, params: { email_address: admin_user.email_address, password: "password123" }

    get root_path
    assert_redirected_to dashboards_index_path
  end

  test "redirects regular users to links page" do
    # Create user role if it doesn't exist
    user_role = Role.find_or_create_by(name: Role::USER)

    # Create regular user
    regular_user = User.create!(
      email_address: "regular_test@example.com",
      password: "password123",
      name: "Regular User"
    )
    regular_user.roles << user_role

    post session_url, params: { email_address: regular_user.email_address, password: "password123" }

    get root_path
    assert_redirected_to links_path
  end

  test "shows marketing page to unauthenticated users" do
    get root_path
    assert_response :success
    assert_select "h1", text: /On the Way!/i
  end
end
