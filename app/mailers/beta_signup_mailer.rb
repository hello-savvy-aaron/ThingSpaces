class BetaSignupMailer < ApplicationMailer
  # Use environment variable for from address in production, fallback to default
  default from: ENV.fetch("MAILER_FROM_ADDRESS", "ThingSpaces <noreply@thingspaces.com>"),
          reply_to: ENV.fetch("MAILER_REPLY_TO", "support@thingspaces.com")

  def confirmation_email
    @beta_signup = params[:beta_signup]

    mail(
      to: @beta_signup.email_address,
      subject: "Welcome to the ThingSpaces Beta!"
    ) do |format|
      format.html
      format.text
    end
  rescue StandardError => e
    # Log email errors but don't break the signup flow
    Rails.logger.error "Failed to send beta signup email to #{@beta_signup&.email_address}: #{e.message}"
    raise if Rails.env.production? # Re-raise in production for monitoring
  end
end
