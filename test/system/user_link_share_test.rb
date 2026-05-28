require "application_system_test_case"

class UserLinkShareTest < ApplicationSystemTestCase
  test "share button appears after user link generation" do
    visit root_path

    # Open QR modal
    click_button "Grab a User Link"

    # Modal should be visible
    assert_selector "dialog#qr-modal", visible: true

    # Share FAB should be hidden initially
    assert_selector "#share-fab", visible: false

    # Fill in URL and submit
    fill_in "Enter URL", with: "https://example.com"
    click_button "QR Me!"

    # Wait for user link to be generated
    assert_selector "#user-link-result svg", wait: 5

    # Share FAB should now be visible
    assert_selector "#share-fab", visible: true
  end

  test "clicking share FAB reveals share options" do
    visit root_path

    # Generate user link
    click_button "Grab a User Link"
    fill_in "Enter URL", with: "https://example.com"
    click_button "QR Me!"

    # Wait for share FAB to appear
    assert_selector "#share-fab", visible: true, wait: 5

    # Share options should be hidden initially
    assert_selector ".fab-options button", visible: false

    # Click FAB to reveal options
    find("label.fab").click

    # Share options should now be visible
    assert_selector ".fab-options button[title='Share via Text']", visible: true
    assert_selector ".fab-options button[title='Share via Email']", visible: true
    assert_selector ".fab-options button[title='Copy Link']", visible: true
  end
end
