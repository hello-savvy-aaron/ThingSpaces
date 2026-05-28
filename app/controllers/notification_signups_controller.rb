class NotificationSignupsController < ApplicationController
  allow_unauthenticated_access

  def new
    @notification_signup = NotificationSignup.new
  end

  def create
    @notification_signup = NotificationSignup.new(notification_signup_params)

    if @notification_signup.save
      redirect_to root_path, notice: "Thanks! We'll notify you when we launch."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def notification_signup_params
    params.expect(notification_signup: [ :email_address ])
  end
end
