# Preview all emails at http://localhost:3000/rails/mailers/beta_signup_mailer
class BetaSignupMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/beta_signup_mailer/confirmation_email
  def confirmation_email
    BetaSignupMailer.confirmation_email
  end
end
