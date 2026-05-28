module Admin
  class BetaSignupsController < ApplicationController
    include AdminAuthorization

    def index
      @beta_signups = BetaSignup.order(created_at: :desc)
    end
  end
end
