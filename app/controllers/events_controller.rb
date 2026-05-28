class EventsController < ApplicationController
  allow_unauthenticated_access
  skip_forgery_protection only: :create

  def create
    event_name = params[:event_name]
    metadata = params[:metadata] || {}

    # Validate event name is one of our defined constants
    valid_events = [
      Event::PAGE_VIEW,
      Event::BETA_MODAL_OPENED,
      Event::QR_CODE_CLICKED
    ]

    unless valid_events.include?(event_name)
      head :unprocessable_entity
      return
    end

    Event.track(
      event_name,
      user: authenticated? ? Current.user : nil,
      metadata: metadata.merge(
        ip_address: request.remote_ip,
        user_agent: request.user_agent,
        referer: request.referer
      )
    )

    head :ok
  end
end
