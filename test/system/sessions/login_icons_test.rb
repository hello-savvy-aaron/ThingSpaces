require "application_system_test_case"

class LoginIconsTest < ApplicationSystemTestCase
  test "login page displays all required icons" do
    visit new_session_path

    # Email icon - SVG inside email field label
    assert_selector "label.input svg", count: 4 # mail, key, eye, eye-off

    # Sign In button has arrow icon
    assert_selector "button[type='submit'] svg"
  end

  test "password toggle changes icon on click" do
    visit new_session_path

    password_field = find("input[type='password']")
    toggle_button = find("label.swap")

    # Initially password field is hidden
    assert_equal "password", password_field[:type]

    # Click the toggle
    toggle_button.click

    # Password field should now be visible as text
    assert_equal "text", password_field[:type]
  end
end
