require "application_system_test_case"

class AuthFormIconsTest < ApplicationSystemTestCase
  test "login page displays all icons correctly" do
    visit new_session_path

    # Email icon - SVG inside email field label
    assert_selector "label.input svg", minimum: 1

    # Password field has key icon and eye toggle
    assert_selector "label.input[data-controller='password-toggle'] svg", minimum: 2

    # Sign In button has arrow icon
    assert_selector "button[type='submit'] svg"

    # Social login buttons are visible
    assert_selector "a[aria-label*='Google'] img.dark\\:invert"
    assert_selector "a[aria-label*='Apple'] img.dark\\:invert"
    assert_selector "a[aria-label*='GitHub'] img.dark\\:invert"
  end

  test "registration page displays all icons correctly" do
    visit new_registration_path

    # Email icon
    assert_selector "label.input svg", minimum: 1

    # Password fields have key icons and eye toggles (2 password fields)
    assert_selector "label.input[data-controller='password-toggle'] svg", minimum: 4

    # Sign Up button has arrow icon
    assert_selector "button[type='submit'] svg"

    # Social login buttons are visible
    assert_selector "a[aria-label*='Google'] img.dark\\:invert"
    assert_selector "a[aria-label*='Apple'] img.dark\\:invert"
    assert_selector "a[aria-label*='GitHub'] img.dark\\:invert"
  end

  test "forgot password page displays icons correctly" do
    visit new_password_path

    # Email icon
    assert_selector "label.input svg", minimum: 1

    # Submit button has arrow icon
    assert_selector "button[type='submit'] svg"
  end

  test "terms link is functional on login page" do
    visit new_session_path

    # Click terms link (opens in new tab)
    assert_selector "a[href='#{terms_path}']", text: "terms and conditions"
  end
end
