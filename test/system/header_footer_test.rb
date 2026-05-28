require "application_system_test_case"

class HeaderFooterTest < ApplicationSystemTestCase
  test "theme switcher appears next to user dropdown in header" do
    # Create and sign in user
    user = User.create!(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    visit new_session_path
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Verify user dropdown is present
    assert_selector "button", text: user.email_address

    # Verify theme switcher is present in header
    assert_selector "[data-controller='theme-switcher']"
  end

  test "footer appears for logged in users" do
    # Create and sign in user
    user = User.create!(
      email_address: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    visit new_session_path
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign in"

    # Verify footer is present
    assert_selector "footer"
    assert_text "© #{Time.current.year} ThingSpaces"
  end
end
