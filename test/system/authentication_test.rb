require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  setup do
    OmniAuth.config.test_mode = true
  end

  teardown do
    OmniAuth.config.test_mode = false
  end

  test "user can register with email and password" do
    visit new_registration_url

    fill_in "Email address", with: "newuser@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"

    click_on "Sign up"

    assert_text "Welcome! You have signed up successfully"
    assert_current_path dashboards_index_path
  end

  test "user can sign in with email and password" do
    user = create(:user, email_address: "user@example.com", password: "password123")

    visit new_session_url

    fill_in "Email address", with: "user@example.com"
    fill_in "Password", with: "password123"

    click_on "Sign in"

    assert_text "Signed in successfully"
    assert_current_path root_path
  end

  test "user cannot sign in with invalid password" do
    user = create(:user, email_address: "user@example.com", password: "password123")

    visit new_session_url

    fill_in "Email address", with: "user@example.com"
    fill_in "Password", with: "wrongpassword"

    click_on "Sign in"

    assert_text "Invalid email or password"
    assert_current_path new_session_path
  end

  test "user can sign out" do
    user = create(:user, email_address: "user@example.com", password: "password123")

    visit new_session_url
    fill_in "Email address", with: "user@example.com"
    fill_in "Password", with: "password123"
    click_on "Sign in"

    click_on "Sign out"

    assert_text "Signed out successfully"
    assert_current_path root_path
  end

  test "user can sign in with Google OAuth" do
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
      provider: "google_oauth2",
      uid: "123456",
      info: { email: "oauth@example.com", name: "OAuth User" }
    })

    visit new_session_url

    click_on "Sign in with Google"

    assert_text "Signed in!"
    assert_current_path dashboards_index_path

    user = User.find_by(email_address: "oauth@example.com")
    assert_not_nil user
    assert_equal 1, user.omni_auth_identities.count
  end

  test "user can sign in with GitHub OAuth" do
    OmniAuth.config.mock_auth[:github] = OmniAuth::AuthHash.new({
      provider: "github",
      uid: "654321",
      info: { email: "github@example.com", name: "GitHub User" }
    })

    visit new_session_url

    click_on "Sign in with GitHub"

    assert_text "Signed in!"
    assert_current_path dashboards_index_path

    user = User.find_by(email_address: "github@example.com")
    assert_not_nil user
    assert_equal 1, user.omni_auth_identities.count
  end

  test "authenticated user can link OAuth provider" do
    user = create(:user, email_address: "user@example.com", password: "password123")
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new({
      provider: "google_oauth2",
      uid: "123456",
      info: { email: user.email_address, name: "Test User" }
    })

    # Sign in
    visit new_session_url
    fill_in "Email address", with: "user@example.com"
    fill_in "Password", with: "password123"
    click_on "Sign in"

    # Link Google account
    click_on "Link Google"

    assert_text "Account linked!"
    user.reload
    assert_equal 1, user.omni_auth_identities.count
    assert_equal "google_oauth2", user.omni_auth_identities.first.provider
  end

  test "rate limiting prevents brute force login attempts" do
    user = create(:user, email_address: "user@example.com", password: "password123")

    visit new_session_url

    # Attempt 11 failed logins (rate limit is 10)
    11.times do
      fill_in "Email address", with: "user@example.com"
      fill_in "Password", with: "wrongpassword"
      click_on "Sign in"
    end

    assert_text "Too many requests"
  end

  test "OAuth failure shows error message" do
    OmniAuth.config.mock_auth[:google_oauth2] = :invalid_credentials

    visit new_session_url
    click_on "Sign in with Google"

    assert_text "Authentication failed, please try again"
    assert_current_path new_session_path
  end
end
