class SitemapsController < ApplicationController
  allow_unauthenticated_access

  def index
    @base_url = "https://#{request.host}"

    # Core pages with priority and change frequency
    @pages = [
      { loc: root_url, priority: 1.0, changefreq: "daily", lastmod: Date.today },
      { loc: user_link_generator_url, priority: 0.9, changefreq: "weekly", lastmod: Date.today },
      { loc: blog_url, priority: 0.8, changefreq: "weekly", lastmod: Date.today }
    ]

    # Add public user link view pages (recent codes only, limit for performance)
    @user_links = UserLink.order(created_at: :desc).limit(1000)

    # Add published blog posts
    @blog_posts = Post.published.order(published_at: :desc)

    respond_to do |format|
      format.xml
    end
  end
end
