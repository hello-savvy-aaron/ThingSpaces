# == Schema Information
#
# Table name: posts
#
#  id               :bigint           not null, primary key
#  author           :string
#  category         :string
#  content          :text
#  content_format   :string
#  excerpt          :text
#  featured         :boolean
#  keywords         :string
#  meta_description :string
#  meta_title       :string
#  published_at     :datetime
#  read_time        :integer
#  slug             :string
#  title            :string
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_posts_on_category      (category)
#  index_posts_on_featured      (featured)
#  index_posts_on_published_at  (published_at)
#  index_posts_on_slug          (slug) UNIQUE
#
class Post < ApplicationRecord
  # Active Storage attachment for featured image
  has_one_attached :featured_image

  # Validations
  validates :title, presence: true, length: { maximum: 200 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/, message: "only allows lowercase letters, numbers, and hyphens" }
  validates :content, presence: true
  validates :excerpt, length: { maximum: 500 }
  validates :meta_description, presence: true, length: { maximum: 160 }
  validates :content_format, inclusion: { in: %w[html markdown], message: "%{value} is not a valid format" }
  validate :validate_featured_image

  # Callbacks
  before_validation :generate_slug, if: :title_changed?
  before_validation :set_meta_title, if: :title_changed?
  before_validation :set_content_format
  before_save :calculate_read_time

  # Scopes
  scope :published, -> { where.not(published_at: nil).where("published_at <= ?", Time.current).order(published_at: :desc) }
  scope :draft, -> { where(published_at: nil).order(created_at: :desc) }
  scope :featured, -> { where(featured: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :recent, -> { published.limit(10) }

  # Class methods
  def self.featured_post
    published.featured.first || published.first
  end

  # Instance methods
  def published?
    published_at.present? && published_at <= Time.current
  end

  def draft?
    !published?
  end

  def to_param
    slug
  end

  def rendered_content
    if content_format == "markdown"
      markdown_renderer.render(content).html_safe
    else
      content.html_safe
    end
  end

  def formatted_published_date
    published_at&.strftime("%B %d, %Y")
  end

  def seo_title
    meta_title.presence || title
  end

  def seo_description
    meta_description.presence || excerpt.presence || content.truncate(160)
  end

  private

  def generate_slug
    return if slug.present? && !title_changed?

    base_slug = title.parameterize
    new_slug = base_slug
    counter = 1

    while Post.exists?(slug: new_slug, id: !new_record? ? [ "not equal to ?", id ] : nil)
      new_slug = "#{base_slug}-#{counter}"
      counter += 1
    end

    self.slug = new_slug
  end

  def set_meta_title
    self.meta_title = title if meta_title.blank?
  end

  def set_content_format
    self.content_format ||= "html"
  end

  def calculate_read_time
    return unless content.present?

    # Average reading speed: 200 words per minute
    words = content.split.size
    self.read_time = (words / 200.0).ceil
  end

  def markdown_renderer
    @markdown_renderer ||= Redcarpet::Markdown.new(
      Redcarpet::Render::HTML.new(
        hard_wrap: true,
        link_attributes: { target: "_blank", rel: "noopener noreferrer" }
      ),
      autolink: true,
      tables: true,
      fenced_code_blocks: true,
      strikethrough: true,
      highlight: true,
      footnotes: true
    )
  end

  def validate_featured_image
    return unless featured_image.attached?

    # Validate content type
    unless featured_image.content_type.in?(%w[image/png image/jpeg image/webp])
      errors.add(:featured_image, "must be a PNG, JPEG, or WebP image")
    end

    # Validate file size
    if featured_image.byte_size > 5.megabytes
      errors.add(:featured_image, "must be less than 5MB")
    end
  end
end
