class UserLinksController < ApplicationController
  allow_unauthenticated_access
  layout "guest", only: [ :index, :show ]

  # GET /qr-code-generator - SEO-optimized landing page
  def index
    @meta_tags = page_meta_tags(
      title: "Free QR Code Generator with Memorable Short Links",
      description: "Create QR codes instantly with memorable, easy-to-share short URLs. Free, no sign-up required. Generate custom QR codes for marketing, events, and business cards."
    )
  end

  # GET /q/:short_code/view - Public QR code view page
  def show
    @user_link = UserLink.find_by!(short_code: params[:short_code])

    # Regenerate QR code for display
    short_url = @user_link.short_url(host: request.host_with_port)
    qrcode = RQRCode::QRCode.new(short_url)
    @svg = qrcode.as_svg(
      module_size: 6,
      standalone: true,
      use_path: true,
      viewbox: true
    )

    @meta_tags = page_meta_tags(
      title: "QR Code - #{@user_link.short_code}",
      description: "View and download this QR code. Scan to visit #{@user_link.metadata['url'] || 'the destination URL'}."
    )
  end

  def generate
    url = params[:url]
    custom_short_code = params[:custom_short_code]
    photo = params[:photo]

    if url.blank?
      render turbo_stream: turbo_stream.update("qr-code-result", partial: "user_links/error", locals: { message: "Please enter a URL" }), status: :unprocessable_entity
      return
    end

    # Add https:// if no protocol is present
    url = "https://#{url}" unless url.match?(/\A\w+:\/\//)

    # Store the original URL in metadata
    url = url.strip

    # Track user link creation in database first (to get short_code)
    begin
      @user_link = UserLink.create_for_user(
        authenticated? ? Current.user : nil,
        {
          url: url,
          ip_address: request.remote_ip,
          user_agent: request.user_agent,
          referer: request.referer
        },
        custom_short_code: custom_short_code.presence
      )

      # Attach photo if provided and user is authenticated
      if photo.present? && authenticated?
        @user_link.photo.attach(photo)
      end
    rescue ActiveRecord::RecordInvalid => e
      error_message = if e.record.errors[:short_code].any?
                       "Custom short code #{e.record.errors[:short_code].join(', ')}"
      elsif e.record.errors[:photo].any?
                       "Photo #{e.record.errors[:photo].join(', ')}"
      else
                       "Failed to create user link: #{e.message}"
      end
      render turbo_stream: turbo_stream.update("qr-code-result", partial: "user_links/error", locals: { message: error_message }), status: :unprocessable_entity
      return
    end

    # Send SMS notification (async, won't block response)
    # DISABLED: Commenting out SMS notifications temporarily
    # begin
    #   SmsNotificationMailer.user_link_created(@user_link).deliver_later
    # rescue StandardError => e
    #   Rails.logger.error("Failed to send SMS notification: #{e.message}")
    #   # Don't fail the request if SMS fails
    # end

    # Generate QR code SVG using the short URL
    short_url = @user_link.short_url(host: request.host_with_port)
    qrcode = RQRCode::QRCode.new(short_url)
    svg = qrcode.as_svg(
      module_size: 6,
      standalone: true,
      use_path: true,
      viewbox: true
    )

    friendly_url = @user_link.friendly_url(host: request.host_with_port)

    # Return multiple turbo streams: update result AND update counter
    render turbo_stream: [
      turbo_stream.update("qr-code-result", partial: "user_links/result", locals: { svg: svg, url: url, short_url: short_url, friendly_slug: @user_link.short_code, friendly_url: friendly_url, user_link: @user_link }),
      turbo_stream.replace("qr-code-counter", partial: "user_links/counter", locals: { count: UserLink.count })
    ]
  end

  def update
    @user_link = UserLink.find(params[:id])

    # Update name if provided
    @user_link.name = params[:user_link][:name] if params[:user_link][:name]

    # Update email in metadata if provided
    if params[:user_link][:email].present?
      @user_link.metadata ||= {}
      old_email = @user_link.metadata["email"]
      @user_link.metadata["email"] = params[:user_link][:email]
    end

    # Attach photo if provided
    if params[:user_link][:photo].present?
      @user_link.photo.attach(params[:user_link][:photo])
    end

    if @user_link.save
      # Send email if email was just added
      if params[:user_link][:email].present? && params[:user_link][:email] != old_email
        begin
          UserLinkMailer.send_user_link(@user_link, params[:user_link][:email], host: request.host_with_port).deliver_later
          Rails.logger.info("User link email queued for #{params[:user_link][:email]}")
        rescue StandardError => e
          Rails.logger.error("Failed to send user link email: #{e.message}")
        end
      end

      render json: { success: true, message: "User link updated successfully" }, status: :ok
    else
      render json: { success: false, errors: @user_link.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
