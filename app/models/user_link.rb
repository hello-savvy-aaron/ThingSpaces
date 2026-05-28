# == Schema Information
#
# Table name: user_links
#
#  id            :bigint           not null, primary key
#  code          :string           not null
#  friendly_code :string
#  metadata      :json
#  name          :string
#  short_code    :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :bigint
#
# Indexes
#
#  index_user_links_on_code           (code) UNIQUE
#  index_user_links_on_created_at     (created_at)
#  index_user_links_on_friendly_code  (friendly_code) UNIQUE
#  index_user_links_on_short_code     (short_code) UNIQUE
#  index_user_links_on_user_id        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class UserLink < ApplicationRecord
  include ShortCodeGenerator

  belongs_to :user, optional: true
  has_one_attached :photo

  validates :code, presence: true, uniqueness: true
  validates :photo, content_type: { in: [ "image/png", "image/jpeg", "image/gif", "image/webp" ],
                                     message: "must be a valid image format (PNG, JPG, GIF, or WebP)" },
                    size: { less_than: 5.megabytes, message: "must be less than 5MB" },
                    if: -> { photo.attached? }
  validates :short_code, presence: true, uniqueness: true, format: {
    with: /\A[a-z0-9]+\z/,
    message: "can only contain lowercase letters and numbers"
  }, length: { minimum: 6, maximum: 6 }
  validates :friendly_code, uniqueness: true, allow_nil: true, format: {
    with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/,
    message: "can only contain lowercase letters, numbers, and hyphens (no leading/trailing hyphens)"
  }, length: { minimum: 3, maximum: 50 }

  # Scopes for common queries
  scope :recent, -> { order(created_at: :desc) }
  scope :by_user, ->(user) { where(user: user) }

  # Generate unique codes before creation
  before_validation :generate_code, on: :create
  before_validation :generate_short_code_value, on: :create
  before_validation :generate_friendly_code_value, on: :create

  # Broadcast counter update after creation
  after_create_commit :broadcast_counter_update

  # Class method to create or find existing user link
  def self.create_for_user(user = nil, metadata = {}, custom_short_code: nil)
    url = metadata[:url]

    # If custom friendly code is provided, always create a new user link (don't reuse existing)
    if custom_short_code.present?
      # Normalize custom friendly code (lowercase, strip whitespace)
      normalized_code = custom_short_code.to_s.strip.downcase

      return create!(
        user: user,
        metadata: metadata,
        friendly_code: normalized_code
      )
    end

    return create!(user: user, metadata: metadata) if url.blank?

    # For authenticated users, find their existing user link for this URL
    if user.present?
      existing = where(user: user)
                   .where("metadata->>'url' = ?", url)
                   .order(created_at: :desc)
                   .first

      return existing if existing.present?
    else
      # For anonymous users, find any existing user link for this URL
      existing = where("metadata->>'url' = ?", url)
                   .order(created_at: :desc)
                   .first

      return existing if existing.present?
    end

    # Create new if not found
    create!(user: user, metadata: metadata)
  end

  # Get the full short URL for this user link
  def short_url(host: nil)
    return nil unless short_code.present?

    # Use provided host, or fall back to default host
    base_host = host || Rails.application.routes.default_url_options[:host] || "localhost:3000"
    protocol = Rails.env.production? ? "https" : "http"

    "#{protocol}://#{base_host}/q/#{short_code}"
  end

  # Get the friendly URL (uses friendly_code for human-readable URLs)
  def friendly_url(host: nil)
    return nil unless friendly_code.present?

    # Use provided host, or fall back to default host
    base_host = host || Rails.application.routes.default_url_options[:host] || "localhost:3000"
    protocol = Rails.env.production? ? "https" : "http"

    "#{protocol}://#{base_host}/q/#{friendly_code}"
  end

  private

  def generate_code
    self.code ||= SecureRandom.uuid
  end

  def generate_short_code_value
    # Only generate if not already set (allows custom short codes)
    return if short_code.present?

    # Generate a very short random code (6 characters)
    max_attempts = 10
    max_attempts.times do
      code = self.class.generate_short_code(length: 6)
      unless UserLink.exists?(short_code: code)
        self.short_code = code
        return
      end
    end

    raise "Unable to generate unique short code"
  end

  def generate_friendly_code_value
    # Only generate if not already set
    return if friendly_code.present?

    # Generate truly friendly URLs like "happy-dolphin" using Faker
    max_attempts = 10
    max_attempts.times do
      adjective = Faker::Adjective.positive.downcase.gsub(/[^a-z]/, "")
      animal = Faker::Creature::Animal.name.downcase.gsub(/[^a-z]/, "").split.first

      # Skip if either part is too short
      next if adjective.length < 3 || animal.length < 3

      code = "#{adjective}-#{animal}"

      # Check if this code is unique
      unless UserLink.exists?(friendly_code: code)
        self.friendly_code = code
        return
      end
    end

    # Fallback: use short_code if we can't generate a unique friendly code
    self.friendly_code = short_code
  end

  def broadcast_counter_update
    Turbo::StreamsChannel.broadcast_update_to(
      "user_link_counter",
      target: "user-link-counter",
      partial: "user_links/counter",
      locals: { count: UserLink.count }
    )
  end
end
