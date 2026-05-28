class LinksController < ApplicationController
  def index
    @user_links = Current.user.user_links.order(created_at: :desc)
  end
end
