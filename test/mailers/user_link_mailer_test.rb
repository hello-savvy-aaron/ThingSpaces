require "test_helper"

class UserLinkMailerTest < ActionMailer::TestCase
  # Email functionality removed per user request
  # test "send_user_link" do
  #   user_link = user_links(:one)
  #   mail = UserLinkMailer.send_user_link(user_link, "test@example.com", host: "localhost:3000")
  #   assert_equal "Your QR Code - #{user_link.short_code}", mail.subject
  #   assert_equal [ "test@example.com" ], mail.to
  #   assert_match "Hi", mail.body.encoded
  # end
end
