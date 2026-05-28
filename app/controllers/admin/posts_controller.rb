module Admin
  class PostsController < ApplicationController
    include AdminAuthorization

    def index
      @posts = Post.order(created_at: :desc)
    end
  end
end
