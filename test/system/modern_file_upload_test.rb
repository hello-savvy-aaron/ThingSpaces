require "application_system_test_case"

class ModernFileUploadTest < ApplicationSystemTestCase
  test "file upload shows modern UI with file preview" do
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

    # Visit user links form
    visit user_link_generator_path

    # Verify modern file upload UI elements are present
    assert_selector "[data-controller='image-preview']"
    assert_selector "[data-image-preview-target='dropzone']"
    assert_text "Drop image here or click to browse"
    assert_selector ".badge", text: "Optional"
  end

  test "file preview shows file info after selection" do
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

    # Visit user links form
    visit user_link_generator_path

    # Attach a file
    file_path = Rails.root.join("test/fixtures/files/test_image.png")
    attach_file "user_link[image]", file_path, make_visible: true

    # Verify preview container appears
    assert_selector "[data-image-preview-target='previewContainer']:not(.hidden)"
    assert_selector ".badge", text: "Ready"
  end
end
