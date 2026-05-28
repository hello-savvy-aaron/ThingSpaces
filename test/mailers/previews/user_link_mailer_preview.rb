# Preview all emails at http://localhost:3000/rails/mailers/user_link_mailer
class UserLinkMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/user_link_mailer/send_user_link
  def send_user_link
    UserLinkMailer.send_user_link
  end
end
