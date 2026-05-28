module Admin
  class UsersController < ApplicationController
    include AdminAuthorization

    def index
      @users = User.includes(:roles).order(created_at: :desc)
    end
  end
end
