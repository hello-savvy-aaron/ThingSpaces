class DashboardsController < ApplicationController
  def index
    @user_link_count = Current.user.user_links.count
  end
end
