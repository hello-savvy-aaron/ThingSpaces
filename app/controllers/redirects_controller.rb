class RedirectsController < ApplicationController
  allow_unauthenticated_access

  def show
    # Look up user link by either short_code or friendly_code
    code = params[:short_code]
    @user_link = UserLink.find_by(short_code: code) || UserLink.find_by(friendly_code: code)

    raise ActiveRecord::RecordNotFound if @user_link.nil?

    # Track the redirect/click
    track_redirect

    # Redirect to the original URL
    redirect_to @user_link.metadata["url"], allow_other_host: true, status: :moved_permanently
  rescue ActiveRecord::RecordNotFound
    render plain: "QR code not found", status: :not_found
  end

  private

  def track_redirect
    # Track user link click in events table
    Event.track(
      Event::QR_CODE_CLICKED,
      user: authenticated? ? Current.user : nil,
      metadata: {
        user_link_id: @user_link.id,
        short_code: @user_link.short_code,
        url: @user_link.metadata["url"],
        ip_address: request.remote_ip,
        user_agent: request.user_agent,
        referer: request.referer
      }
    )
  end
end
