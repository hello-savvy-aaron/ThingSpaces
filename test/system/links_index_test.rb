require "application_system_test_case"

class LinksIndexTest < ApplicationSystemTestCase
  test "links page displays with DaisyUI list" do
    # Create a user and sign in
    user = User.create!(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )

    # Create a user link
    user.user_links.create!(
      code: SecureRandom.uuid,
      short_code: "test123",
      friendly_code: "happy-test",
      metadata: { url: "https://example.com" },
      name: "Test Link"
    )

    # Visit links page (would normally require authentication)
    visit links_path

    # Verify DaisyUI menu list structure
    assert_selector "ul.menu"
    assert_selector "ul.menu li"
  end

  test "empty links page shows create prompt" do
    visit links_path

    assert_text "No Links Yet"
    assert_text "Create your first link"
    assert_selector "a.btn.btn-primary", text: "Create Your First Link"
  end
end
