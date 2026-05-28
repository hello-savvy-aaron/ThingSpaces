module Admin
  class UserLinksController < ApplicationController
    include AdminAuthorization

    def index
      @user_links = UserLink.order(created_at: :desc)
    end
  end
end
