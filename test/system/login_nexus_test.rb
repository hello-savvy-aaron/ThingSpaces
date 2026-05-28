require "application_system_test_case"

class LoginNexusTest < ApplicationSystemTestCase
  test "login page has Nexus-style fieldsets" do
    visit new_session_url

    # Verify fieldsets are present
    assert_selector "fieldset.fieldset", count: 2
    assert_selector "legend.fieldset-legend", text: "Email Address"
    assert_selector "legend.fieldset-legend", text: "Password"
  end

  test "login page has Google OAuth button" do
    visit new_session_url

    assert_selector "img[alt='Google']"
    assert_text "Login with Google"

    # Verify the link points to Google OAuth
    assert_selector "a[href='/auth/google_oauth2']"
  end

  test "login page has terms checkbox" do
    visit new_session_url

    assert_selector "input[type='checkbox']#agreement"
    assert_text "I agree with terms and conditions"
  end

  test "login buttons are displayed side by side" do
    visit new_session_url

    # Verify the flex container exists with proper classes
    assert_selector "div.flex.sm\\:flex-row", count: 1

    # Verify both buttons are present within the flex container
    within "div.flex.sm\\:flex-row" do
      assert_selector "button.btn.btn-primary.flex-1", text: "Login"
      assert_selector "a.btn.btn-ghost.flex-1", text: "Login with Google"
    end
  end
end
