module Admin
  class EventsController < ApplicationController
    include AdminAuthorization

    def index
      @events = Event.order(created_at: :desc)
    end
  end
end
