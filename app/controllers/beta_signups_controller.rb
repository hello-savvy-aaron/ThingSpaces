class BetaSignupsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create

  def create
    @beta_signup = BetaSignup.new(beta_signup_params)

    # Track beta signup submission event
    Event.track(
      Event::BETA_SIGNUP_SUBMITTED,
      user: authenticated? ? Current.user : nil,
      metadata: { email_address: beta_signup_params[:email_address] }
    )

    if @beta_signup.save
      # Send confirmation email
      # Use deliver_now in development so letter_opener opens immediately
      # Use deliver_later in production with Solid Queue
      if Rails.env.development?
        BetaSignupMailer.with(beta_signup: @beta_signup).confirmation_email.deliver_now
      else
        BetaSignupMailer.with(beta_signup: @beta_signup).confirmation_email.deliver_later
      end

      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("beta-modal", partial: "beta_signups/success") }
        format.html { redirect_to root_path, notice: "Thanks for signing up! Check your email." }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("beta-modal-content", partial: "beta_signups/form", locals: { beta_signup: @beta_signup }) }
        format.html { redirect_to root_path, alert: "There was a problem with your signup." }
      end
    end
  end

  private

  def beta_signup_params
    params.require(:beta_signup).permit(:email_address)
  end
end
