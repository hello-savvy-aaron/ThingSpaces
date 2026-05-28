# == Schema Information
#
# Table name: user_links
#
#  id            :bigint           not null, primary key
#  code          :string           not null
#  friendly_code :string
#  metadata      :json
#  name          :string
#  short_code    :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :bigint
#
# Indexes
#
#  index_user_links_on_code           (code) UNIQUE
#  index_user_links_on_created_at     (created_at)
#  index_user_links_on_friendly_code  (friendly_code) UNIQUE
#  index_user_links_on_short_code     (short_code) UNIQUE
#  index_user_links_on_user_id        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
require "test_helper"

class UserLinkTest < ActiveSupport::TestCase
  test "should generate unique code before creation" do
    user_link = UserLink.create!

    assert_not_nil user_link.code
    assert user_link.code.length > 0
  end

  test "should create QR code without user" do
    unique_url = "https://unique-test-#{SecureRandom.hex(4)}.com"

    assert_difference("UserLink.count") do
      UserLink.create_for_user(nil, { url: unique_url })
    end

    user_link = UserLink.last
    assert_nil user_link.user
    assert_equal({ "url" => unique_url }, user_link.metadata)
  end

  test "should create QR code with user" do
    user = users(:one)
    unique_url = "https://unique-test-#{SecureRandom.hex(4)}.com"

    assert_difference("UserLink.count") do
      UserLink.create_for_user(user, { url: unique_url })
    end

    user_link = UserLink.last
    assert_equal user, user_link.user
  end

  test "should enforce unique code" do
    user_link1 = UserLink.create!(code: "unique-code-123")
    user_link2 = UserLink.new(code: "unique-code-123")

    assert_not user_link2.valid?
    assert_includes user_link2.errors[:code], "has already been taken"
  end

  test "should require code" do
    user_link = UserLink.new

    # Skip the before_validation callback to test the validation itself
    user_link.define_singleton_method(:generate_code) { }
    user_link.code = nil

    assert_not user_link.valid?
    assert_includes user_link.errors[:code], "can't be blank"
  end

  test "should generate unique short code" do
    user_link = UserLink.create!

    assert_not_nil user_link.short_code
    # Friendly codes like "happy-dolphin" are longer than base62 codes
    assert user_link.short_code.length >= 3, "Short code should be at least 3 characters"
    assert user_link.short_code.length <= 50, "Short code should be at most 50 characters"
  end

  test "should return short URL" do
    user_link = UserLink.create!(metadata: { url: "https://example.com" })

    short_url = user_link.short_url
    assert_not_nil short_url
    assert_includes short_url, "/q/#{user_link.short_code}"
  end

  test "should enforce unique short code" do
    user_link1 = UserLink.create!
    user_link2 = UserLink.new(code: SecureRandom.uuid, short_code: user_link1.short_code)

    assert_not user_link2.valid?
    assert_includes user_link2.errors[:short_code], "has already been taken"
  end
end
