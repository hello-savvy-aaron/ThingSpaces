class SmsNotificationMailer < ApplicationMailer
  # Sends SMS notification via email-to-SMS gateway when QR code is created
  # Requires ENV variables: SMS_PHONE_NUMBER and SMS_CARRIER_GATEWAY
  #
  # Carrier gateways:
  # - AT&T: txt.att.net
  # - Verizon: vtext.com
  # - T-Mobile: tmomail.net
  # - Sprint: messaging.sprintpcs.com
  # - Google Fi: msg.fi.google.com
  #
  def user_link_created(user_link)
    return unless sms_configured?

    @user_link = user_link
    @url = user_link.metadata["url"]
    @short_url = user_link.short_url
    @user_type = user_link.user.present? ? "User" : "Anonymous"
    @timestamp = Time.current.strftime("%m/%d %I:%M%p")

    # Build SMS gateway email
    phone = ENV["SMS_PHONE_NUMBER"]
    gateway = ENV["SMS_CARRIER_GATEWAY"]
    sms_email = "#{phone}@#{gateway}"

    mail(
      to: sms_email,
      subject: "", # Empty subject for cleaner SMS
      content_type: "text/plain"
    )
  end

  private

  def sms_configured?
    ENV["SMS_PHONE_NUMBER"].present? && ENV["SMS_CARRIER_GATEWAY"].present?
  end
end
