class MarketingsController < ApplicationController
  allow_unauthenticated_access
  layout "guest"

  def index
    # Marketing landing page for visitors
  end
end
