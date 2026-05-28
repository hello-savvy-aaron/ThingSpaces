require "application_system_test_case"

class UserLinkPhotoUploadTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  setup do
    @user = users(:one)
  end

  test "authenticated user can upload photo with link" do
    # Sign in first
    visit new_session_path
    fill_in "Email address", with: @user.email_address
    fill_in "Password", with: "Secret1*3*5*"
    click_button "Sign in"

    # Navigate to QR code generator
    visit user_links_path

    # Fill in URL
    fill_in "url", with: "https://example.com"

    # Expand photo upload section
    find("div.collapse", text: "Add a Photo to Your QR Code").click

    # Attach photo
    attach_file "photo", Rails.root.join("test/fixtures/files/test_image.png"), make_visible: true

    # Submit form
    click_button "Generate QR Code"

    # Verify photo is displayed in results
    assert_selector "img[alt='Uploaded photo']"
  end

  test "unauthenticated user cannot see photo upload option" do
    visit user_links_path

    # Photo upload section should not be present
    assert_no_selector "div.collapse", text: "Add a Photo to Your QR Code"
  end
end
