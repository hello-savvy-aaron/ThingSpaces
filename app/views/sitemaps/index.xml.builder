xml.instruct!
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  # Core pages
  @pages.each do |page|
    xml.url do
      xml.loc page[:loc]
      xml.lastmod page[:lastmod].iso8601 if page[:lastmod]
      xml.changefreq page[:changefreq]
      xml.priority page[:priority]
    end
  end

  # QR code view pages
  @qr_codes.each do |qr_code|
    xml.url do
      xml.loc qr_code_view_url(qr_code.short_code)
      xml.lastmod qr_code.created_at.iso8601
      xml.changefreq "monthly"
      xml.priority 0.6
    end
  end

  # Blog posts
  @blog_posts.each do |post|
    xml.url do
      xml.loc blog_post_url(post.slug)
      xml.lastmod post.updated_at.iso8601
      xml.changefreq "monthly"
      xml.priority 0.7
    end
  end
end
