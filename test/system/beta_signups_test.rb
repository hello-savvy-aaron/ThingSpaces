require "application_system_test_case"

class BetaSignupsTest < ApplicationSystemTestCase
  test "opening beta signup modal from homepage" do
    visit root_path

    # Click the "Sign Up for the Beta" button
    click_button "Sign Up for the Beta"

    # Modal should be visible with form
    assert_selector "dialog#beta-modal", visible: true
    assert_selector "h3", text: "Sign Up for the Beta"
    assert_selector "input[type='email']"
  end

  test "submitting beta signup form with valid email" do
    visit root_path

    click_button "Sign Up for the Beta"

    # Fill in email and submit
    fill_in "Email Address", with: "test@example.com"
    click_button "Let me know!"

    # Should show success message
    assert_text "You're on the list!"
    assert_text "Check your email"

    # Should create beta signup record
    assert_equal 1, BetaSignup.count
    assert_equal "test@example.com", BetaSignup.last.email_address
  end

  test "showing error for duplicate email" do
    BetaSignup.create!(email_address: "existing@example.com")

    visit root_path
    click_button "Sign Up for the Beta"

    fill_in "Email Address", with: "existing@example.com"
    click_button "Let me know!"

    # Should show error message
    assert_text "has already been taken"

    # Should not create duplicate record
    assert_equal 1, BetaSignup.count
  end
end
