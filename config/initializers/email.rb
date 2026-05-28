# Email configuration validation and setup
# This initializer validates email settings in production and provides helpful error messages

if Rails.env.production?
  # Validate required email configuration
  required_vars = %w[SMTP_USERNAME SMTP_PASSWORD]

  missing_vars = required_vars.select do |var|
    ENV[var].blank? && Rails.application.credentials.dig(:smtp, var.downcase.split("_").last.to_sym).blank?
  end

  if missing_vars.any?
    Rails.logger.warn "⚠️  Missing email configuration: #{missing_vars.join(', ')}"
    Rails.logger.warn "⚠️  Emails will fail to send until SMTP credentials are configured."
    Rails.logger.warn "⚠️  Set environment variables or use: rails credentials:edit"
  else
    Rails.logger.info "✓ Email delivery configured: #{ENV.fetch('SMTP_ADDRESS', 'smtp.sendgrid.net')}"
  end
end

# Email Provider Quick Setup Guide:
#
# === SendGrid (Recommended) ===
# SMTP_ADDRESS=smtp.sendgrid.net
# SMTP_PORT=587
# SMTP_USERNAME=apikey
# SMTP_PASSWORD=<your-sendgrid-api-key>
# SMTP_AUTHENTICATION=plain
# SMTP_DOMAIN=thingspaces.com
#
# === AWS SES ===
# SMTP_ADDRESS=email-smtp.us-east-1.amazonaws.com
# SMTP_PORT=587
# SMTP_USERNAME=<your-ses-username>
# SMTP_PASSWORD=<your-ses-password>
# SMTP_AUTHENTICATION=login
# SMTP_DOMAIN=thingspaces.com
#
# === Mailgun ===
# SMTP_ADDRESS=smtp.mailgun.org
# SMTP_PORT=587
# SMTP_USERNAME=<your-mailgun-username>
# SMTP_PASSWORD=<your-mailgun-password>
# SMTP_AUTHENTICATION=plain
# SMTP_DOMAIN=thingspaces.com
#
# === Postmark ===
# SMTP_ADDRESS=smtp.postmarkapp.com
# SMTP_PORT=587
# SMTP_USERNAME=<your-postmark-server-token>
# SMTP_PASSWORD=<your-postmark-server-token>
# SMTP_AUTHENTICATION=plain
# SMTP_DOMAIN=thingspaces.com
#
# === Gmail (Not recommended for production) ===
# SMTP_ADDRESS=smtp.gmail.com
# SMTP_PORT=587
# SMTP_USERNAME=<your-gmail-address>
# SMTP_PASSWORD=<app-specific-password>
# SMTP_AUTHENTICATION=plain
# SMTP_DOMAIN=gmail.com
