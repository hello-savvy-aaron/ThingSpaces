class BlogController < ApplicationController
  allow_unauthenticated_access
  include SeoHelper

  def index
    @featured_post = Post.featured_post
    @posts = Post.published.where.not(id: @featured_post&.id).limit(9)

    @meta_tags = page_meta_tags(
      title: "Blog - QR Code Tips, Marketing Strategies & Tech Insights",
      description: "Discover expert tips on QR codes, URL shortening, digital marketing strategies, and technology insights. Learn how to maximize your QR code campaigns and boost engagement."
    )
  end

  def show
    @post = Post.published.find_by!(slug: params[:slug])

    # Build image URL for Open Graph if featured image attached
    image_url = if @post.featured_image.attached?
                  url_for(@post.featured_image)
    else
                  nil
    end

    @meta_tags = page_meta_tags(
      title: @post.seo_title,
      description: @post.seo_description,
      image: image_url
    )
  rescue ActiveRecord::RecordNotFound
    redirect_to blog_path, alert: "Blog post not found"
  end
end
