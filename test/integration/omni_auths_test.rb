require "test_helper"

class OmniAuthsTest < ActionDispatch::IntegrationTest
  setup do
    OmniAuth.config.test_mode = true
    @google_auth = OmniAuth::AuthHash.new({
      provider: "google_oauth2",
      uid: "123456789",
      info: { email: "test@example.com", name: "Test User" }
    })
    @github_auth = OmniAuth::AuthHash.new({
      provider: "github",
      uid: "987654321",
      info: { email: "github@example.com", name: "GitHub User" }
    })
  end

  teardown do
    OmniAuth.config.test_mode = false
  end

  test "should create new user and sign in via Google OAuth" do
    OmniAuth.config.mock_auth[:google_oauth2] = @google_auth

    assert_difference [ "User.count", "OmniAuthIdentity.count" ], 1 do
      get "/auth/google_oauth2/callback", env: { "omniauth.auth" => @google_auth }
    end

    assert_redirected_to dashboards_index_url
    assert_equal "Signed in!", flash[:notice]
    assert_not_nil cookies[:session_id]

    user = User.find_by(email_address: "test@example.com")
    assert_equal "123456789", user.omni_auth_identities.first.uid
    assert_equal "google_oauth2", user.omni_auth_identities.first.provider
  end

  test "should create new user and sign in via GitHub OAuth" do
    OmniAuth.config.mock_auth[:github] = @github_auth

    assert_difference [ "User.count", "OmniAuthIdentity.count" ], 1 do
      get "/auth/github/callback", env: { "omniauth.auth" => @github_auth }
    end

    assert_redirected_to dashboards_index_url
    assert_equal "Signed in!", flash[:notice]
  end

  test "should link OAuth identity to existing user by email" do
    user = create(:user, email_address: "test@example.com")
    OmniAuth.config.mock_auth[:google_oauth2] = @google_auth

    assert_difference "OmniAuthIdentity.count", 1 do
      assert_no_difference "User.count" do
        get "/auth/google_oauth2/callback", env: { "omniauth.auth" => @google_auth }
      end
    end

    user.reload
    assert_equal 1, user.omni_auth_identities.count
    assert_equal "google_oauth2", user.omni_auth_identities.first.provider
  end

  test "should sign in existing OAuth user" do
    user = create(:user, email_address: "test@example.com")
    create(:omni_auth_identity, user: user, provider: "google_oauth2", uid: "123456789")
    OmniAuth.config.mock_auth[:google_oauth2] = @google_auth

    assert_no_difference [ "User.count", "OmniAuthIdentity.count" ] do
      get "/auth/google_oauth2/callback", env: { "omniauth.auth" => @google_auth }
    end

    assert_redirected_to dashboards_index_url
    assert_equal "Signed in!", flash[:notice]
  end
end
