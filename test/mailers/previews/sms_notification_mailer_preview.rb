# Preview all emails at http://localhost:3000/rails/mailers/sms_notification_mailer
class SmsNotificationMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/sms_notification_mailer/user_link_created
  def user_link_created
    SmsNotificationMailer.user_link_created
  end
end
