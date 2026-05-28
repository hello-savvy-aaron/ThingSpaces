module Admin
  class NotificationSignupsController < ApplicationController
    include AdminAuthorization

    def index
      @notification_signups = NotificationSignup.order(created_at: :desc)
    end
  end
end
