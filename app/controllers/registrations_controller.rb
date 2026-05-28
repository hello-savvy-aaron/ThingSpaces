class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_registration_url, alert: "Try again later." }
  layout "guest"

  def new
    @user = User.new

    # Track registration started event
    Event.track(Event::REGISTRATION_STARTED)
  end

  def create
    @user = User.new(user_params)

    if @user.save
      # Assign default user role
      @user.add_role(Role::USER)

      # Track successful registration
      Event.track(
        Event::REGISTRATION_COMPLETED,
        user: @user,
        metadata: { email_address: @user.email_address }
      )

      start_new_session_for @user
      redirect_to after_authentication_url, notice: "Welcome! Your account has been created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def user_params
      params.require(:user).permit(:email_address, :password, :password_confirmation)
    end
end
