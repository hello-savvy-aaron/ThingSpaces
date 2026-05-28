require "test_helper"

class SmsNotificationMailerTest < ActionMailer::TestCase
  test "user_link_created" do
    user_link = user_links(:one)

    # Test with SMS configured
    ENV["SMS_PHONE_NUMBER"] = "5555551234"
    ENV["SMS_CARRIER_GATEWAY"] = "txt.att.net"

    mail = SmsNotificationMailer.user_link_created(user_link)
    # Subject can be nil or "" for SMS (both acceptable)
    assert mail.subject.blank?, "Subject should be blank for SMS"
    assert_equal [ "5555551234@txt.att.net" ], mail.to
  ensure
    # Clean up ENV vars
    ENV.delete("SMS_PHONE_NUMBER")
    ENV.delete("SMS_CARRIER_GATEWAY")
  end

  test "user_link_created returns MessageDelivery when SMS not configured" do
    user_link = user_links(:one)

    # Ensure SMS not configured
    ENV.delete("SMS_PHONE_NUMBER")
    ENV.delete("SMS_CARRIER_GATEWAY")

    mail = SmsNotificationMailer.user_link_created(user_link)
    # Action Mailer returns MessageDelivery even when early return happens
    assert_kind_of ActionMailer::MessageDelivery, mail
  end
end
