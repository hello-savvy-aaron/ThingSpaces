require "application_system_test_case"

class LoginPageElementsTest < ApplicationSystemTestCase
  test "login page has email icon inside input" do
    visit new_session_path

    # Check for mail icon in the email field wrapper
    assert_selector "label.input span.iconify.lucide--mail"
  end

  test "login page has key icon and eye toggle in password field" do
    visit new_session_path

    # Check for key icon in password field wrapper
    assert_selector "label.input span.iconify.lucide--key"

    # Check for eye icon toggle button
    assert_selector "button[data-action='click->password-toggle#toggle']"
    assert_selector "span.iconify.lucide--eye"
  end

  test "login page has terms and conditions checkbox" do
    visit new_session_path

    # Check for checkbox
    assert_selector "input[type='checkbox'][name='agree_to_terms']"

    # Check for terms link
    assert_selector "a.link-primary", text: "terms and conditions"
  end

  test "sign in button has arrow icon" do
    visit new_session_path

    # Check button has arrow icon
    assert_selector "button[type='submit'] span.iconify.lucide--arrow-right"
  end
end
