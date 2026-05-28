class PhoneSessionsController < ApplicationController
  allow_unauthenticated_access

  # GET /phone_sessions/new - Phone number input form
  def new
  end

  # POST /phone_sessions - Send verification code
  def create
    phone_number = normalize_phone_number(params[:phone_number])

    if phone_number.blank?
      flash.now[:alert] = "Please enter a valid phone number"
      render :new, status: :unprocessable_entity
      return
    end

    # Create verification code
    verification = PhoneVerification.create_for_phone(
      phone_number,
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )

    # TODO: Send SMS using Twilio or similar service
    # For now, we'll just display the code in development
    if Rails.env.development?
      flash[:notice] = "Development mode: Your verification code is #{verification.code}"
    else
      # In production, send via SMS service
      # SmsService.send_verification_code(phone_number, verification.code)
      flash[:notice] = "Verification code sent to #{phone_number}"
    end

    redirect_to verify_phone_session_path(phone_number: phone_number)
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = "Invalid phone number format. Please use international format (e.g., +1234567890)"
    render :new, status: :unprocessable_entity
  end

  # GET /phone_sessions/verify - Verification code input form
  def verify
    @phone_number = params[:phone_number]

    if @phone_number.blank?
      redirect_to new_phone_session_path, alert: "Please enter your phone number first"
    end
  end

  # POST /phone_sessions/confirm - Verify code and authenticate
  def confirm
    phone_number = normalize_phone_number(params[:phone_number])
    code = params[:code]

    if PhoneVerification.verify_code(phone_number, code)
      # Find or create user with this phone number
      user = User.find_or_initialize_by(phone_number: phone_number)

      if user.new_record?
        # New user - set temporary email and password
        user.email_address = "#{SecureRandom.hex(8)}@phone.thingspaces.com"
        user.password = SecureRandom.base64(64).truncate_bytes(64)
        user.phone_verified_at = Time.current
        user.save!
      else
        # Existing user - update verification timestamp
        user.update!(phone_verified_at: Time.current)
      end

      # Start new session
      start_new_session_for(user)
      redirect_to after_authentication_url, notice: "Successfully signed in!"
    else
      flash.now[:alert] = "Invalid or expired verification code"
      @phone_number = phone_number
      render :verify, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.message
    @phone_number = phone_number
    render :verify, status: :unprocessable_entity
  end

  private

  def normalize_phone_number(phone)
    # Remove all non-digit characters except +
    normalized = phone.to_s.gsub(/[^\d+]/, "")

    # Add + prefix if not present and starts with country code
    normalized = "+#{normalized}" unless normalized.start_with?("+")

    normalized
  end
end
