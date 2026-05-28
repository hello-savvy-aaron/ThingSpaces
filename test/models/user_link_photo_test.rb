require "test_helper"

class UserLinkPhotoTest < ActiveSupport::TestCase
  self.use_transactional_tests = true
  test "should attach photo to user link" do
    user_link = UserLink.create!(
      code: SecureRandom.uuid,
      short_code: "test01",
      friendly_code: "test-link",
      metadata: { url: "https://example.com" }
    )
    file = fixture_file_upload("test_image.png", "image/png")

    user_link.photo.attach(file)

    assert user_link.photo.attached?
    assert_equal "test_image.png", user_link.photo.filename.to_s
  end

  test "should validate photo content type" do
    user_link = UserLink.create!(
      code: SecureRandom.uuid,
      short_code: "test02",
      friendly_code: "test-link2",
      metadata: { url: "https://example.com" }
    )
    file = fixture_file_upload("test_document.txt", "text/plain")

    user_link.photo.attach(file)

    assert_not user_link.valid?
    assert_includes user_link.errors[:photo], "must be a valid image format (PNG, JPG, GIF, or WebP)"
  end
end
